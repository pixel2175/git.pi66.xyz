local sh = require("sh")
local config = require("config")

local M = {}

local TAGS = { include = true, extends = true, import = true, from = true }

-- Two cheap rolling sums plus the length. Pure Lua, so checking a template
-- costs no process. Not cryptographic: it only has to notice an edit.
function M.hash(text)
	local a, b = 5381, 0
	for i = 1, #text do
		local c = text:byte(i)
		a = (a * 33 + c) % 4294967296
		b = (b * 131 + c) % 4294967296
	end
	return string.format("%08x%08x%x", a, b, #text)
end

-- Templates named by include / extends / import / from inside one source.
function M.deps(source)
	local list = {}
	for tag, name in source:gmatch("{%%%-?%s*(%a+)%s+[\"']([^\"']+)[\"']") do
		if TAGS[tag] then
			list[#list + 1] = name
		end
	end
	return list
end

-- Fingerprint of a template and everything it pulls in, however deep.
-- It changes when the template or any file it includes changes, so it answers
-- "is a page made from this template out of date?" without touching other pages.
function M.hash_of(name)
	local seen, order = {}, {}

	local function visit(file)
		if seen[file] then
			return
		end
		seen[file] = true
		local source = sh.read(config.templates .. "/" .. file)
		order[#order + 1] = file .. "\0" .. (source or "<missing>")
		if source then
			local deps = M.deps(source)
			table.sort(deps)
			for _, dep in ipairs(deps) do
				visit(dep)
			end
		end
	end

	visit(name)
	return M.hash(table.concat(order, "\0"))
end

return M
