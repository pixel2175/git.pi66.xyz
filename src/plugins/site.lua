-- Turns repositories into pages. Commit pages never change, so an update
-- only writes the ones that are missing.
local sh = require("sh")
local git = require("git")
local repos = require("repos")
local config = require("config")

local M = {}

local log = merodi.log

-- Written once per repository page, in this order.
local pages = {
	{ "index.html", "repo.md" },
	{ "files/index.html", "files.md" },
	{ "commits/index.html", "commits.md" },
	{ "refs/index.html", "refs.md" },
	{ "license/index.html", "license.md" },
}

local function render(template, out)
	local source = sh.read(config.templates .. "/" .. template)
	if not source then
		error("missing template: " .. template)
	end
	sh.mkdirp(sh.dirname(out))
	sh.write(out, merodi.compile.convert(source))
end

-- Changes whenever a template changes, so old pages get rebuilt.
local function templates_sum()
	return sh.trim(sh.run("cat " .. sh.q(config.templates) .. "/* | cksum"))
end

local function names(list)
	local set = {}
	for _, name in ipairs(list) do
		set[name] = true
	end
	return set
end

-- Writes the commit pages that are missing and removes the ones that are gone.
local function sync_commits(repo, out)
	local done = names(sh.ls(out .. "/commit"))
	local wanted = {}
	local written = 0

	for _, commit in ipairs(repo.commits) do
		wanted[commit.short] = true
		if not done[commit.short] then
			merodi.jinja.set("commit", git.show(repo, commit))
			render("commit.md", out .. "/commit/" .. commit.short .. "/index.html")
			written = written + 1
		end
	end

	local removed = 0
	for name in pairs(done) do
		if not wanted[name] then
			sh.rm(out .. "/commit/" .. name)
			removed = removed + 1
		end
	end

	return written, removed
end

-- Brings one repository up to date. With full, every page is written again.
-- Returns "up to date", "updated" or "empty".
function M.update(path, full)
	local name = git.name(path)
	local out = config.dest .. "/" .. name:lower()
	local stamp = templates_sum() .. "\n" .. git.signature(path)
	local old = sh.read(out .. "/.stamp")

	if not full and old == stamp then
		return "up to date"
	end

	local repo = git.load(path)
	if not repo then
		return "empty"
	end

	-- Templates changed since the last run: every page is stale.
	if full or not old or old:match("^[^\n]*") ~= stamp:match("^[^\n]*") then
		sh.rm(out)
	end

	merodi.jinja.set("repo", repo)
	git.export(repo, out .. "/raw")
	for _, page in ipairs(pages) do
		render(page[2], out .. "/" .. page[1])
	end

	local written, removed = sync_commits(repo, out)
	sh.write(out .. "/.stamp", stamp)

	log.info(string.format("%s: %d new commit page(s), %d removed", repo.name, written, removed))
	return "updated"
end

-- The repository list, newest activity first.
function M.index()
	local list = {}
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

	merodi.jinja.set("repos", list)
	render("index.md", config.dest .. "/index.html")
end

-- Removes the output of repositories that no longer exist.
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
end

-- Update the given repository paths (all of them when none are given).
function M.update_many(paths, full)
	for _, path in ipairs(paths or repos.paths()) do
		local status = M.update(path, full)
		if status ~= "updated" then
			log.info(git.name(path) .. ": " .. status)
		end
	end
end

-- Everything: all repositories, the index, stale output and static files.
function M.all(full)
	M.update_many(nil, full)
	M.index()
	M.prune()
	M.static()
end

return M
