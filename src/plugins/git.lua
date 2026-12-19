local sh = require("sh")

local M = {}

local PATCH_LIMIT = 256 * 1024
local DATE = "--date='format:%Y-%m-%d %H:%M'"

local function git(path, args)
	return sh.run("git -c core.quotepath=false -C " .. sh.q(path) .. " " .. args)
end

local function split(s, sep)
	local fields = {}
	for field in (s .. sep):gmatch("(.-)" .. sep) do
		fields[#fields + 1] = field
	end
	return fields
end

local function esc(s)
	return (s:gsub("[&<>\"|`*_%[%]{}\\]", function(c)
		return "&#" .. c:byte() .. ";"
	end))
end

local function urlenc(s)
	return (s:gsub("[^%w%-%._~/]", function(c)
		return string.format("%%%02X", c:byte())
	end))
end

local function human(bytes)
	local units, i = { "B", "KB", "MB", "GB" }, 1
	bytes = tonumber(bytes)
	while bytes >= 1024 and i < #units do
		bytes, i = bytes / 1024, i + 1
	end
	return i == 1 and bytes .. " B" or string.format("%.1f %s", bytes, units[i])
end

local classes = { ["+"] = "add", ["-"] = "del" }

local function color(patch)
	local header = false
	return (patch:gsub("[^\n]+", function(line)
		local class
		if line:sub(1, 10) == "diff --git" then
			header, class = true, "meta"
		elseif line:sub(1, 2) == "@@" then
			header, class = false, "hunk"
		elseif header then
			class = "meta"
		else
			class = classes[line:sub(1, 1)]
		end
		return class and string.format('<span class="%s">%s</span>', class, line) or line
	end))
end

function M.gitdir(path)
	return sh.trim(git(path, "rev-parse --absolute-git-dir"))
end

function M.name(path)
	local name = (path:gsub("/+$", "")):match("([^/]+)$")
	return (name:gsub("%.git$", ""))
end

function M.description(path)
	local text = sh.read(M.gitdir(path) .. "/description") or ""
	text = sh.trim(text)
	return text:match("^Unnamed repository") and "" or text
end

function M.signature(path)
	return git(path, "for-each-ref --format='%(objectname) %(refname)'")
		.. git(path, "symbolic-ref -q HEAD")
		.. M.description(path)
end

function M.age(secs)
	local units = { { 31536000, "y" }, { 2592000, "mo" }, { 86400, "d" }, { 3600, "h" }, { 60, "min" } }
	for _, unit in ipairs(units) do
		if secs >= unit[1] then
			return math.floor(secs / unit[1]) .. " " .. unit[2]
		end
	end
	return "now"
end

function M.summary(path)
	local time = tonumber(sh.trim(git(path, "log -1 --all --format='%ct'")))
	if not time then
		return nil
	end
	local name = M.name(path)
	return {
		name = name,
		slug = name:lower(),
		path = path,
		description = esc(M.description(path)),
		time = time,
		age = M.age(math.max(os.time() - time, 0)),
	}
end

local function parse_commits(log)
	local commits = {}

	for record in log:gmatch("\30([^\30]*)") do
		local meta, file_list = record:match("^(.-)\29(.*)$")

		if meta then
			local f = split(meta, "\31")
			local files, added, removed = {}, 0, 0

			for line in file_list:gmatch("[^\n]+") do
				local add, remove, filename = line:match("^([%d%-]+)\t([%d%-]+)\t(.+)$")

				if add then
					local status = "M"
					if add == "-" then
						status, add, remove = "bin", 0, 0
					else
						add, remove = tonumber(add), tonumber(remove)
						if add > 0 and remove == 0 then
							status = "A"
						elseif add == 0 and remove > 0 then
							status = "D"
						end
					end

					files[#files + 1] = {
						name = esc(filename),
						added = add,
						removed = remove,
						status = status,
					}
					added, removed = added + add, removed + remove
				end
			end

			commits[#commits + 1] = {
				hash = f[1]:match("%x+"),
				short = f[2],
				author = esc(f[4]),
				date = f[5],
				subject = esc(f[6]),
				body = esc(sh.trim(f[7])),
				stats = { files = files, added = added, removed = removed },
			}
		end
	end

	return commits
end

local function parse_refs(path, namespace)
	local format = "%(HEAD)%09%(refname:short)%09%(objectname:short=8)"
		.. "%09%(*objectname:short=8)%09%(creatordate:short)%09%(contents:subject)"
	local list = {}

	local out = git(path, "for-each-ref --sort=-creatordate --format='" .. format .. "' " .. namespace)
	for line in out:gmatch("[^\n]+") do
		local f = split(line, "\t")
		list[#list + 1] = {
			current = f[1] == "*",
			name = esc(f[2]),
			hash = f[4] ~= "" and f[4] or f[3],
			date = f[5],
			subject = esc(f[6]),
		}
	end
	return list
end

function M.load(path)
	local log = git(path, "log --all --numstat --abbrev=8 " .. DATE
		.. " --format='%x1e%H%x1f%h%x1f%p%x1f%an%x1f%ad%x1f%s%x1f%b%x1d'")
	local commits = parse_commits(log)

	if #commits == 0 then
		return nil
	end

	local name = M.name(path)
	local slug = name:lower()
	local ref = git(path, "rev-parse -q --verify HEAD"):match("%x+") and "HEAD" or commits[1].hash

	local function show(filename)
		return git(path, "show " .. sh.q(ref .. ":" .. filename))
	end

	local files, readme, license = {}, nil, nil

	for line in git(path, "ls-tree -r -l " .. ref):gmatch("[^\n]+") do
		local size, filename = line:match("^%d+ blob %x+%s+(%d+)\t(.+)$")

		if filename then
			files[#files + 1] = {
				path = esc(filename),
				url = "/" .. slug .. "/raw/" .. urlenc(filename),
				size = human(size),
			}

			local lower = filename:lower()
			if not readme and lower:match("^readme%.?%a*$") then
				readme = lower:match("%.md$") and show(filename) or "<pre>" .. esc(show(filename)) .. "</pre>"
			elseif not license and lower:match("^licen[sc]e%.?%a*$") then
				license = "<pre>" .. esc(show(filename)) .. "</pre>"
			end
		end
	end

	return {
		name = name,
		slug = slug,
		path = path,
		ref = ref,
		description = esc(M.description(path)),
		commits = commits,
		files = files,
		refs = { branches = parse_refs(path, "refs/heads"), tags = parse_refs(path, "refs/tags") },
		readme = readme,
		license = license,
	}
end

function M.show(repo, commit)
	local out = git(repo.path, "show -m --first-parent --patch --format= " .. commit.hash)

	if #out > PATCH_LIMIT then
		out = (out:sub(1, PATCH_LIMIT):gsub("\n[^\n]*$", "")) .. "\n... diff truncated"
	end

	local shown = {}
	for key, value in pairs(commit) do
		shown[key] = value
	end
	shown.patch = color(esc(out))
	shown.diff_pre = '<pre class="diff"><code>' .. shown.patch .. "</code></pre>"
	shown.body_pre = shown.body ~= "" and '<pre class="body">' .. shown.body .. "</pre>" or ""
	return shown
end

function M.export(repo, dir)
	sh.rm(dir)
	sh.mkdirp(dir)
	sh.exec("git -C " .. sh.q(repo.path) .. " archive " .. repo.ref .. " | tar -x -C " .. sh.q(dir))
end

return M
