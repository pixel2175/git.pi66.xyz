-- Settings. Set GIT_REPOS to the folder(s) holding the git repositories,
-- separated by ":" when there is more than one.
local tree = merodi.config.tree
local release = merodi.build.mode() == "release"

local roots = {}
for root in (os.getenv("GIT_REPOS") or ""):gmatch("[^:]+") do
	roots[#roots + 1] = (root:gsub("/+$", ""))
end

local dest = (release and tree.release_dest or tree.draft_dest):gsub("/+$", "")

local static_dest = release and ((dest:match("^(.*)/[^/]+$") or ".") .. "/static") or (dest .. "/static")

return {
	release = release,
	roots = roots,
	dest = dest,
	static_src = "src/static",
	static_dest = static_dest,
	templates = tree.templates,
	markdown = tree.markdown,
	plugins = tree.plugins,
}
