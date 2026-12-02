merodi.hook("help", function ()
	print("merodi hook build              everything (what \"merodi build\" does for repos)")
	print("merodi hook update [repo...]   add missing commits, refresh pages and the index")
	print("merodi hook rebuild [repo...]  write every page again")
	print("merodi hook index              refresh the index page only")
	print("merodi hook prune              remove output of deleted repositories")
	print("merodi hook static             copy the static files")
	print("merodi hook list               show repositories and how many pages exist")
end)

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

-- Repository names from the command line to paths.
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
	site.update_many(resolve(args), full)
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

local watched = {}

local function under(path, dir)
	return path:sub(1, #dir + 1) == dir .. "/"
end

local function merodi_build()
	local exe = sh.trim(sh.run("readlink /proc/$PPID/exe"))
	if exe == "" then
		exe = "merodi"
	end
	sh.exec(sh.q(exe) .. " build" .. (config.release and " --release" or ""))
end

function M.watch_setup()
	for _, dir in ipairs({ config.markdown, config.templates, config.static_src, config.plugins }) do
		merodi.watch.add(dir)
	end

	for _, root in ipairs(config.roots) do
		merodi.watch.add(root)
	end

	for _, path in ipairs(repos.paths()) do
		local gitdir = git.gitdir(path)
		if gitdir ~= "" then
			watched[#watched + 1] = { gitdir = gitdir, path = path }
			merodi.watch.add(gitdir)
			for _, ns in ipairs({ "refs/heads", "refs/tags" }) do
				if sh.isdir(gitdir .. "/" .. ns) then
					for _, dir in ipairs(sh.dirs(gitdir .. "/" .. ns)) do
						merodi.watch.add(dir)
					end
				end
			end
		end
	end
end

hook("on_start_watching", function()
	log.info("watching " .. #watched .. " repo(s)")
	merodi_build()
end)

hook("on_file_changed", function(mode, path)
	if mode == "CHMOD" or path:match("%.lock$") then
		return
	end

	if under(path, config.plugins) then
		log.warn("plugins changed, restart merodi watch")
	elseif under(path, config.templates) then
		site.update_many(nil)
		site.index()
	elseif under(path, config.static_src) then
		site.static()
	elseif under(path, config.markdown) then
		merodi_build()
	else
		for _, repo in ipairs(watched) do
			if path == repo.gitdir or under(path, repo.gitdir) then
				site.update(repo.path)
				site.index()
				return
			end
		end
		site.all()
	end
end)

return M
