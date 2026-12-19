# git.pi66.xyz

A static web interface for my Git server, built with [Merodi](https://github.com/pixel2175/merodi).

## Setup

You need `merodi` (built from the repo), Node.js and git.

```sh
export GIT_REPOS=/srv/git
make watch
make release
```

`GIT_REPOS` is the folder that holds the repositories. Use `:` to give more than one.

## Output

- `make watch` builds into `draft/` and serves it on http://localhost:3000
- `make release` builds into `public/html/` and copies the static files to `public/static/`

## Commands

```sh
merodi hook update [repo...]
merodi hook rebuild [repo...]
merodi hook index
merodi hook prune
merodi hook static
merodi hook build
merodi hook list
merodi hook changed MODE PATH
```

- `update` adds the missing commit pages and refreshes the index
- `rebuild` writes every page again
- `index` refreshes the home page
- `prune` removes the pages of deleted repos
- `static` copies `src/static`
- `build` does everything
- `list` shows the repos and their pages
- `changed` does what `watch` does for one changed file, without the server (`merodi hook changed WRITE src/templates/index.md`)

## Watch

`make watch` only writes what a change feeds:

| You change | What is written |
|---|---|
| `src/templates/index.md` | `index.html` |
| `src/templates/repo.md`, `files.md`, `commits.md`, `refs.md`, `license.md` | that page of every repo |
| `src/templates/commit.md` | the newest commit pages (see below) |
| `layout.md`, `tabs.md`, `repo-nav.md` | every page that includes it, through `include` |
| `src/md/x.md` | `x.html` |
| `src/static/x` | that one file |
| a repo (push, new commit) | that repo and the index |

- Every repo folder has a `.stamp` with the fingerprint of the template (and its includes) that wrote each page, so a page is written again only when its own template changed.
- Repo data stays in memory until its refs change, so a template edit does not ask git again.
- Commit pages: after a `commit.md`, `layout.md`, `tabs.md` or `repo-nav.md` edit, only the newest 5 are written again. Set `WATCH_COMMITS=20` for more. `merodi hook update` or `make release` writes the rest.
- A template with a mistake is reported and the old page stays. The next edit tries again.

## Tests

```sh
make test
```

Builds the site from sample repos with a real `merodi`, checks the pages, then checks that each change writes only the files it should, including a real `merodi watch`.
Use `MERODI=/path/to/merodi make test` if `merodi` is not in `PATH`, and `NO_WATCH=1` to skip the part that starts `merodi watch` (it needs port 3000).

## Notes

- Templates are Markdown only (`:::` blocks, `{.class}` attributes, `[text]{.class}` spans).
  The diff, the commit message and plain-text READMEs are `<pre>` blocks made by `git.lua`, because Markdown cannot colour single lines.
- Commit pages never change, so a build only writes the missing ones.
- A template change writes only the pages of that template. `merodi hook rebuild` writes everything again.
