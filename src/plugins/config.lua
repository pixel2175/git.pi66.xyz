local tree = merodi.config.tree
local release = merodi.build_mode() == "release" or os.getenv("MERODI_RELEASE") == "1"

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
	-- watch mode: when a template changes, only this many commit pages per repo
	-- are written again (newest first). `merodi hook rebuild` or a release writes the rest.
	fast = merodi.action() == "watch" or os.getenv("MERODI_FAST") == "1",
	watch_commits = tonumber(os.getenv("WATCH_COMMITS")) or 5,
	http = {
		host = "localhost",
		port = "3000",
	},
}
