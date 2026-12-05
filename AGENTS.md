# main.blog — how this project works

Personal website of jguegant.github.io. The root repo is mostly glue: everything
interesting lives in **git submodules**.

## Layout

```
main.blog (this repo)
├── deploy.py                  # build a blog and push its output to the live site
├── dependencies.sh            # pip install of the whole stack (run inside a venv)
├── AGENTS.md                  # this file
├── tech.blog/                 # submodule — technical blog (Pelican source)
├── personal.blog/             # submodule — personal blog (Pelican source)
├── Flex/                      # submodule — Pelican theme (fork of alexandrevicenzi/Flex,
│                              #   rebased on latest upstream, local CSS tweaks on top)
└── jguegant.github.io/        # submodule — the live GitHub Pages site
                               #   (index.html redirects to blogs/tech; blogs/<name> = published output)
```

## Stack

- Python 3 + **Pelican 4.12** (static site generator), Markdown content
- Plugins are **PyPI namespace plugins** (`pelican-sitemap`, `pelican-i18n-subsites`),
  listed in `PLUGINS` in each blog's `pelicanconf.py` — no more `pelican-plugins` submodule
- Theme: `Flex` (set via `THEME = "../Flex"`)
- `deploy.py` uses **GitPython**

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
./dependencies.sh          # installs pelican, markdown, GitPython, plugins
./init-submodules.sh       # first checkout only
```

## Everyday commands (inside a blog dir, e.g. tech.blog/)

```bash
make html PELICAN=../.venv/bin/pelican                 # dev build into output/
make devserver PELICAN=../.venv/bin/pelican PORT=8000  # serve + auto-reload at http://127.0.0.1:8000
make publish PELICAN=../.venv/bin/pelican              # production build (publishconf.py, real SITEURL)
```

`publishconf.py` overrides `pelicanconf.py` with the production `SITEURL`
(`https://jguegant.github.io/blogs/<name>`) — it must stay **https**, otherwise
browsers block the CSS as mixed content and the site renders unstyled.

## Deploying

```bash
# from the repo root, with the venv active (deploy.py shells out to `make`):
PATH="$PWD/.venv/bin:$PATH" .venv/bin/python deploy.py tech      # or: personal
```

`deploy.py <name>` requires the blog repo to be **clean and on master**, then:
pushes the blog repo → `make clean && make publish` → copies `output/` into
`jguegant.github.io/blogs/<name>` → commits and pushes the live repo.

## Pushing

- Submodule remotes use **SSH** (`git@github.com:jguegant/...`); the SSH key must be
  in the agent (`ssh-add -l`). The main repo's `origin` is HTTPS without stored
  credentials — push it via `git push git@github.com:jguegant/main.blog.git master`.
- Submodules check out with **detached HEAD**. After committing inside one, attach
  and fast-forward the branch before pushing:
  `git checkout master && git merge --ff-only <sha>` (then `git push origin master`).
- After changing submodules, commit the new pointers in the root repo
  (`git add <submodule>`) and push the root repo too.
- Flex history is kept **rebased** on upstream (`alexandrevicenzi/Flex`), not
  merged; pushing the rebase to the fork needs `--force-with-lease`.

## Content conventions

- Articles/pages are Markdown in `content/`; folders become categories
  (`USE_FOLDER_AS_CATEGORY = True`).
- Link to static assets (images, pdfs) with `{static}/images/...`; link to other
  articles with `{filename}../C++/some-post.md`.
- Feeds: `CATEGORY_FEED_ATOM = 'feeds/{slug}.atom.xml'`.
- Commit identity for this repo: `Jean Guegant <jguegant@gmail.com>`
  (set as local `user.name`/`user.email` in every repo).
