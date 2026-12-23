local sh = require("sh")
local git = require("git")
local repos = require("repos")
local site = require("site")
local config = require("config")

local log = merodi.log

local M = {}

local function safe(name, fn)
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok then
			if merodi.action() == "watch" then
				log.warn(name .. ": " .. tostring(err))
			else
				log.die(name .. ": " .. tostring(err))
			end
		end
	end
end

local function hook(name, fn)
	merodi.hook(name, safe(name, fn))
end

hook("help", function()
	print("merodi hook build              everything, like merodi build")
	print("merodi hook update [repo...]   add missing commits, refresh pages and the index")
	print("merodi hook rebuild [repo...]  write every page again")
	print("merodi hook index              refresh the index page only")
	print("merodi hook prune              remove output of deleted repositories")
	print("merodi hook static             copy the static files")
	print("merodi hook list               show repositories and how many pages exist")
	print("merodi hook changed MODE PATH  what watch does for one changed file, without the server")
end)

local function resolve(args)
	if #args == 0 then
		return nil
	end
	local paths = {}
	for _, arg in ipairs(args) do
		local path = repos.find(arg)
		if not path then
			error("repo not found: " .. arg)
		end
		paths[#paths + 1] = path
	end
	return paths
end

local function update(args, full)
	site.update_many(resolve(args), { full = full })
	site.index()
end

hook("build", function()
	site.all()
end)

hook("update", function(...)
	update({ ... }, false)
end)

hook("rebuild", function(...)
	update({ ... }, true)
end)

hook("index", function()
	site.index()
end)

hook("prune", function()
	site.prune()
end)

hook("static", function()
	site.static()
end)

hook("list", function()
	for _, path in ipairs(repos.paths()) do
		local name = git.name(path)
		local pages = #sh.ls(config.dest .. "/" .. name:lower() .. "/commit")
		local commits = tonumber(sh.trim(sh.run("git -C " .. sh.q(path) .. " rev-list --all --count"))) or 0
		print(string.format("%-24s %5d commits  %5d pages", name, commits, pages))
	end
end)

local watched

local function watch_targets()
	if not watched then
		watched = {}
		for _, path in ipairs(repos.paths()) do
			local gitdir = git.gitdir(path)
			if gitdir ~= "" then
				watched[#watched + 1] = { gitdir = gitdir, path = path }
			end
		end
	end
	return watched
end

local function under(path, dir)
	return path:sub(1, #dir + 1) == dir .. "/"
end

-- editor leftovers (swap, backup, vim's 4913 probe) are not source files
local function noise(path)
	local base = path:match("([^/]+)$") or path
	return base:match("^%.") or base:match("~$") or base:match("%.sw[a-p]$")
		or base == "4913" or base:match("%.lock$") or base:match("%.tmp$")
end

local function merodi_build()
	local exe = sh.trim(sh.run("readlink /proc/$PPID/exe"))
	if exe == "" then
		exe = "merodi"
	end
	sh.exec("MERODI_FAST=1 " .. sh.q(exe) .. " build" .. (config.release and " --release" or ""))
end

function M.watch_setup()
	merodi.watch.http(config.http.host, config.http.port)
	merodi.watch.add_recursive("src")
	merodi.watch.http_mount("src/static", "/static")
	merodi.watch.http_mount(merodi.config.tree.draft_dest, "/")

	merodi.watch.add(config.plugins)
	for _, dir in ipairs({ config.markdown, config.templates, config.static_src }) do
		merodi.watch.add_recursive(dir)
	end

	for _, root in ipairs(config.roots) do
		merodi.watch.add(root)
	end

	for _, target in ipairs(watch_targets()) do
		merodi.watch.add(target.gitdir)
		for _, ns in ipairs({ "refs/heads", "refs/tags" }) do
			if sh.isdir(target.gitdir .. "/" .. ns) then
				for _, dir in ipairs(sh.dirs(target.gitdir .. "/" .. ns)) do
					merodi.watch.add(dir)
				end
			end
		end
	end
end

-- One changed file, and only the work that file needs:
--   src/templates/*   the pages made from that template (and what includes it)
--   src/md/*          that one page
--   src/static/*      that one file
--   a repo's git dir  that repo and the index
-- Returns true when something was written, so the browser reloads only then.
function M.changed(mode, path)
	if mode == "CHMOD" or noise(path) then
		return false
	end

	if under(path, config.plugins) then
		log.warn("plugins changed, restart merodi watch")
		return false
	elseif under(path, config.templates) then
		return site.templates()
	elseif under(path, config.static_src) then
		return site.static_file(mode, path)
	elseif under(path, config.markdown) then
		return site.page(mode, path)
	end

	for _, repo in ipairs(watch_targets()) do
		if path == repo.gitdir or under(path, repo.gitdir) then
			site.update(repo.path, { fast = true })
			site.index()
			return true
		end
	end

	-- a repo was added or removed under GIT_REPOS
	watched = nil
	site.sync({ fast = true })
	return true
end

hook("on_start_watching", function ()
	local url = "http://" .. config.http.host .. ":" .. config.http.port
	merodi.log.info("Start watching on: " .. url)

	if os.execute('xdg-open ' .. url) ~= 0 then
		merodi.log.warn("failed in open the website")
	end
end)

hook("on_file_changed", function(mode, path, server)
	if mode:find("WRITE") and os.execute("merodi build") == 0 then
		server.reload()
	end
end)

hook("changed", function(mode, path)
	if not mode or not path then
		error("usage: merodi hook changed MODE PATH   (MODE: WRITE, CREATE, REMOVE)")
	end
	log.info(M.changed(mode, path) and "changed" or "nothing to do")
end)

return M
