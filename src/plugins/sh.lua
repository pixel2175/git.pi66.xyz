-- Small shell helpers. Everything else goes through these.
local M = {}

-- Quote a string for the shell.
function M.q(s)
	return "'" .. (tostring(s):gsub("'", "'\\''")) .. "'"
end

-- Run a command and return its stdout.
function M.run(cmd)
	local pipe = io.popen(cmd .. " 2>/dev/null")
	local out = pipe:read("*a")
	pipe:close()
	return out
end

-- Run a command, return true when it succeeded.
function M.exec(cmd)
	local ok = os.execute(cmd)
	return ok == true or ok == 0
end

function M.trim(s)
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

function M.read(path)
	local f = io.open(path, "r")
	if not f then
		return nil
	end
	local data = f:read("*a")
	f:close()
	return data
end

function M.write(path, data)
	local f, err = io.open(path, "w")
	if not f then
		error("cannot write " .. path .. ": " .. tostring(err))
	end
	f:write(data)
	f:close()
end

function M.dirname(path)
	return path:match("^(.*)/[^/]+$") or "."
end

function M.mkdirp(path)
	M.exec("mkdir -p " .. M.q(path))
end

function M.rm(path)
	M.exec("rm -rf " .. M.q(path))
end

function M.isdir(path)
	return M.exec("test -d " .. M.q(path))
end

function M.ls(dir)
	local names = {}
	for name in M.run("ls -1A " .. M.q(dir)):gmatch("[^\n]+") do
		names[#names + 1] = name
	end
	return names
end

-- Every directory below dir, dir included.
function M.dirs(dir)
	local list = {}
	for path in M.run("find " .. M.q(dir) .. " -type d"):gmatch("[^\n]+") do
		list[#list + 1] = path
	end
	return list
end

return M
