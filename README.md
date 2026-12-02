# git.pi66.xyz

Static web interface for the [git.pi66.xyz](https://git.pi66.xyz) Git server.
Built with [Merodi](https://github.com/pixel2175/merodi).

## Build

```sh
export GIT_REPOS=/path/to/repos    # folder with the repositories, ":" separates several
merodi build                       # draft build
merodi build --release             # release build
```

A build only writes what is missing. Commit pages never change, so they are
written once. Pages are written again when a template changes.

## Hooks

```sh
merodi hook update [repo...]     # add missing commits, refresh pages and the index
merodi hook rebuild [repo...]    # write every page again
merodi hook index                # refresh the index page
merodi hook prune                # remove output of deleted repositories
merodi hook static               # copy src/static
merodi hook build                # everything
merodi hook list                 # repositories and generated pages
```

`repo` is a path to the repository
