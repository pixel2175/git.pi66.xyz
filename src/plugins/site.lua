local sh = require("sh")
local git = require("git")
local repos = require("repos")
local config = require("config")
local templates = require("templates")

local M = {}

local log = merodi.log

local COMMIT = "commit.md"
local INDEX = "index.md"

-- output file, template
local pages = {
	{ "index.html", "repo.md" },
	{ "files/index.html", "files.md" },
	{ "commits/index.html", "commits.md" },
	{ "refs/index.html", "refs.md" },
	{ "license/index.html", "license.md" },
}

local function render_source(source, out)
	sh.mkdirp(sh.dirname(out))
	sh.write(out, merodi.compile.convert(source))
end

local function render(template, out)
	local source = sh.read(config.templates .. "/" .. template)
	if not source then
		error("missing template: " .. template)
	end
	render_source(source, out)
end

local function names(list)
	local set = {}
	for _, name in ipairs(list) do
		set[name] = true
	end
	return set
end

-- What a repo folder remembers: the refs it was built from and, for every
-- template, the fingerprint of the version that wrote its pages.
-- A page is out of date only when its own template (or something it includes) changed.
local STAMP = "v2"

local function read_stamp(out)
	local text = sh.read(out .. "/.stamp")
	if not text or text:match("^[^\n]*") ~= STAMP then
		return nil
	end
	local stamp = { sums = {} }
	for line in text:gmatch("[^\n]+") do
		local key, value = line:match("^(%S+) (.+)$")
		if key == "sig" then
			stamp.sig = value
		elseif key == "tpl" then
			local name, sum = value:match("^(%S+) (%S+)$")
			if name then
				stamp.sums[name] = sum
			end
		end
	end
	return stamp
end

local function write_stamp(out, sig, sums)
	local lines = { STAMP, "sig " .. sig }
	local keys = {}
	for name in pairs(sums) do
		keys[#keys + 1] = name
	end
	table.sort(keys)
	for _, name in ipairs(keys) do
		lines[#lines + 1] = "tpl " .. name .. " " .. sums[name]
	end
	sh.mkdirp(out)
	sh.write(out .. "/.stamp", table.concat(lines, "\n") .. "\n")
end

-- Repo data stays in memory for as long as its refs do not change, so a template
-- edit in watch mode never asks git again.
local loaded = {}

local function load_repo(path, sig)
	local cached = loaded[path]
	if cached and cached.sig == sig then
		return cached.repo
	end
	local repo = git.load(path)
	loaded[path] = repo and { sig = sig, repo = repo } or nil
	return repo
end

-- Writes the commit pages that are missing and drops those of deleted commits.
-- `stale` means commit.md changed, so existing pages are written again too,
-- newest first, at most `limit` of them (the rest are left for a full build).
local function sync_commits(repo, out, stale, limit)
	local done = names(sh.ls(out .. "/commit"))
	local wanted = {}
	local written, refreshed, partial = 0, 0, false

	for _, commit in ipairs(repo.commits) do
		wanted[commit.short] = true
		local missing = not done[commit.short]
		local redo = stale and not missing

		if redo and limit and refreshed >= limit then
			partial, redo = true, false
		end

		if missing or redo then
			merodi.jinja.set("commit", git.show(repo, commit))
			render(COMMIT, out .. "/commit/" .. commit.short .. "/index.html")
			if missing then
				written = written + 1
			else
				refreshed = refreshed + 1
			end
		end
	end

	local removed = 0
	for name in pairs(done) do
		if not wanted[name] then
			sh.rm(out .. "/commit/" .. name)
			removed = removed + 1
		end
	end

	return written, refreshed, removed, partial
end

-- opts.full       wipe the repo folder and write everything
-- opts.fast       a stale commit template refreshes only a few commit pages
--                 (default: on in `merodi watch`)
-- opts.same_refs  nothing changed in git, only look at templates (no git calls)
function M.update(path, opts)
	opts = opts or {}
	local fast = opts.fast
	if fast == nil then
		fast = config.fast
	end

	local out = config.dest .. "/" .. git.name(path):lower()
	local old = not opts.full and read_stamp(out) or nil

	local want = { [COMMIT] = templates.hash_of(COMMIT) }
	for _, page in ipairs(pages) do
		want[page[2]] = templates.hash_of(page[2])
	end

	local sig
	if opts.same_refs and old then
		sig = old.sig
	else
		sig = templates.hash(git.signature(path))
	end

	local fresh = not old or old.sig ~= sig
	local todo = {}
	for _, page in ipairs(pages) do
		if fresh or old.sums[page[2]] ~= want[page[2]] then
			todo[#todo + 1] = page
		end
	end
	local commits_stale = not old or old.sums[COMMIT] ~= want[COMMIT]

	if not fresh and #todo == 0 and not commits_stale then
		return "up to date"
	end

	local repo = load_repo(path, sig)
	if not repo then
		return "empty"
	end

	if not old then
		sh.rm(out)
	end

	merodi.jinja.set("repo", repo)
	if fresh then
		git.export(repo, out .. "/raw")
	end

	local sums = {}
	for name, sum in pairs(old and old.sums or {}) do
		sums[name] = sum
	end

	local errors, rendered = {}, {}
	for _, page in ipairs(todo) do
		local ok, err = pcall(render, page[2], out .. "/" .. page[1])
		if ok then
			sums[page[2]] = want[page[2]]
			rendered[#rendered + 1] = page[2]
		else
			errors[#errors + 1] = tostring(err)
		end
	end

	local commits = ""
	if fresh or commits_stale then
		local ok, written, refreshed, removed, partial =
			pcall(sync_commits, repo, out, commits_stale, fast and config.watch_commits or nil)
		if ok then
			if not partial then
				sums[COMMIT] = want[COMMIT]
			end
			commits = string.format("; commits: %d new, %d refreshed, %d removed", written, refreshed, removed)
			if partial then
				commits = commits .. " (more are stale, `merodi hook rebuild` writes them)"
			end
		else
			errors[#errors + 1] = tostring(written)
		end
	end

	-- a failed run keeps no sig, so the next run tries the same pages again
	write_stamp(out, #errors == 0 and sig or "failed", sums)
	sh.readable(out)

	log.info(string.format("%s: %s%s", repo.name, #rendered > 0 and table.concat(rendered, " ") or "no page", commits))

	if #errors > 0 then
		error(table.concat(errors, "\n"), 0)
	end
	return "updated"
end

local index_cache

-- opts.cached    reuse the repo list of the last run (only the template changed)
-- opts.if_stale  skip when index.md (and what it includes) is the version already written
function M.index(opts)
	opts = opts or {}
	local out = config.dest .. "/index.html"
	local stamp = config.dest .. "/.index-stamp"
	local sum = templates.hash_of(INDEX)

	if opts.if_stale and sh.read(stamp) == sum then
		return false
	end

	local list = opts.cached and index_cache or nil
	if not list then
		list = {}
		for _, path in ipairs(repos.paths()) do
			local summary = git.summary(path)
			if summary then
				list[#list + 1] = summary
			end
		end

		table.sort(list, function(a, b)
			if a.time ~= b.time then
				return a.time > b.time
			end
			return a.name < b.name
		end)
		index_cache = list
	end

	merodi.jinja.set("repos", list)
	render(INDEX, out)
	sh.readable(out)
	sh.write(stamp, sum)
	log.info("index.html written")
	return true
end

function M.prune()
	local known = {}
	for _, path in ipairs(repos.paths()) do
		known[git.name(path):lower()] = true
	end

	for _, name in ipairs(sh.ls(config.dest)) do
		local dir = config.dest .. "/" .. name
		if not known[name] and sh.read(dir .. "/.stamp") then
			sh.rm(dir)
			log.info("removed " .. name)
		end
	end
end

function M.static()
	sh.rm(config.static_dest)
	sh.mkdirp(sh.dirname(config.static_dest))
	sh.exec("cp -r " .. sh.q(config.static_src) .. " " .. sh.q(config.static_dest))
	sh.readable(config.static_dest)
end

-- One changed file under src/static: copy or remove just that file.
function M.static_file(mode, path)
	local out = config.static_dest .. "/" .. path:sub(#config.static_src + 2)
	if mode == "REMOVE" or mode == "RENAME" then
		sh.rm(out)
	elseif sh.isdir(path) then
		sh.mkdirp(out)
	else
		sh.mkdirp(sh.dirname(out))
		sh.exec("cp -f " .. sh.q(path) .. " " .. sh.q(out))
	end
	sh.readable(config.static_dest)
	log.info("static: " .. path:sub(#config.static_src + 2))
	return true
end

-- One changed file under src/md: write only that page.
function M.page(mode, path)
	local rel = path:sub(#config.markdown + 2)
	local is_md = rel:match("%.md$") ~= nil
	local out = config.dest .. "/" .. (is_md and (rel:gsub("%.md$", ".html")) or rel)

	if mode == "REMOVE" or mode == "RENAME" then
		sh.rm(out)
	elseif sh.isdir(path) then
		sh.mkdirp(out)
	elseif is_md then
		local source = sh.read(path)
		if not source then
			return false
		end
		render_source(source, out)
		sh.readable(out)
	else
		sh.mkdirp(sh.dirname(out))
		sh.exec("cp -f " .. sh.q(path) .. " " .. sh.q(out))
	end
	log.info("page: " .. rel)
	return true
end

local function collect(errors, label, ok, err)
	if not ok then
		errors[#errors + 1] = label .. ": " .. tostring(err)
	end
	return ok
end

local function raise(errors)
	if #errors > 0 then
		error(table.concat(errors, "\n"), 0)
	end
end

function M.update_many(paths, opts)
	local changed, errors = false, {}
	for _, path in ipairs(paths or repos.paths()) do
		local ok, status = pcall(M.update, path, opts)
		if collect(errors, git.name(path), ok, status) then
			if status == "updated" then
				changed = true
			else
				log.info(git.name(path) .. ": " .. status)
			end
		end
	end
	raise(errors)
	return changed
end

-- A template changed: every page type compares its own fingerprint, so only
-- the pages made from that template (directly or through an include) are written.
function M.templates()
	local changed, errors = false, {}

	local ok, wrote = pcall(M.index, { if_stale = true, cached = true })
	if collect(errors, "index.md", ok, wrote) and wrote then
		changed = true
	end

	for _, path in ipairs(repos.paths()) do
		local done, status = pcall(M.update, path, { fast = true, same_refs = true })
		if collect(errors, git.name(path), done, status) and status == "updated" then
			changed = true
		end
	end

	raise(errors)
	return changed
end

-- git or the repo list changed
function M.sync(opts)
	local changed = M.update_many(nil, opts)
	M.index()
	M.prune()
	return changed
end

function M.all(opts)
	M.update_many(nil, opts)
	M.index()
	M.prune()
	M.static()
end

return M
