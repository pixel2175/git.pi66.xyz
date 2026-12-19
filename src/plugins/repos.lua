local sh = require("sh")
local git = require("git")
local config = require("config")

local M = {}

function M.check()
	if #config.roots == 0 then
		error("GIT_REPOS is not set. Example: GIT_REPOS=/srv/git merodi build")
	end
end

function M.paths()
	M.check()
	local list = {}
	for _, root in ipairs(config.roots) do
		for _, name in ipairs(sh.ls(root)) do
			local path = root .. "/" .. name
			if sh.isdir(path) then
				list[#list + 1] = path
			end
		end
	end
	table.sort(list)
	return list
end

function M.find(arg)
	local wanted = git.name(arg):lower()
	for _, path in ipairs(M.paths()) do
		if git.name(path):lower() == wanted then
			return path
		end
	end
end

return M
