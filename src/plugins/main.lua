package.path = "src/plugins/?.lua;" .. package.path

merodi.enable.GFM()
merodi.enable.HTMLAttr()

local hooks = require("hooks")
local site = require("site")

local action = merodi.action()

if action == "build" then
	local ok, err = pcall(site.all)
	if not ok then
		merodi.log.die(tostring(err))
	end
elseif action == "watch" then
	local ok, err = pcall(hooks.watch_setup)
	if not ok then
		merodi.log.die(tostring(err))
	end
end
