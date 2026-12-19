package.path = merodi.config.tree.plugins .. "/?.lua;" .. package.path

merodi.enable.GFM()
merodi.enable.DefinitionList()
merodi.enable.HTMLAttr()

-- runs before first paint, so a saved theme never flashes (layout.md: {% head theme_boot %})
merodi.jinja.set("theme_boot", '<script>try{var t=localStorage.getItem("theme");if(t)document.documentElement.dataset.theme=t}catch(e){}</script>')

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
