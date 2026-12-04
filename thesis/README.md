# The PDF edition

`build.py` compiles the website's chapters, the same `.tex` files in `site/content/`, into one LaTeX
document, `site/agreement-machinery.pdf`, which the site's **Read as PDF** button opens. GitHub runs it on
every push (see `.github/workflows/pages.yml`).

- **Layout:** the Yale Senior Essay template (Linguistics): `yalesenioressay.cls` with its `styles/`,
  `bibliography/` (Unified Style Sheet, author-year) and `assets/` (the crest), copied unchanged. It is a
  memoir class in 11pt Cochineal with Alegreya Sans, and the book opens with the Yale-blue cover, a colophon,
  the title page, the abstract and the contents. Title-page details are at the top of `build.py`.
- **Packages:** the class loads expex, forest, TikZ, biblatex, hyperref and cleveref; `preamble.tex` adds the
  rest the chapters need (multicols, paracol, listings, …). Your own macros come from `site/content/macros.tex`,
  unchanged; where one has the same name as a command from the template's packages (`\tr` and physics's trace),
  yours wins.
- **Chapters** follow the folders in `site/content/chapters/` (see `site/README.md`): each numbered folder becomes a `\chapter` (its `0.tex` right after the heading) and each of its numbered files a `\section`, titled by the file name; `abstract.tex` becomes the Abstract chapter, after the title page;
  with headings inside a page moved down one level, so the contents match the website's (part 2, page 3
  is section 2.3). A page with no text yet appears as its heading and "Not yet drafted."
- **Website-only notation** is translated before compiling:
  - `\headchain{…}` becomes TikZ;
  - `\rnode` / `\ncbar` arrows become TikZ (so no Ghostscript is needed);
  - `\pex \dref{x}` becomes expex's `\pex<x>`;
  - a `\hyperref` to an example label keeps just its words;
  - margin `\comment`s and `nodestream` forms are left out;
  - IPA characters that Cochineal lacks are set in Charis SIL.

To build it on your Mac, press **Read as PDF** in the local preview (`python3 site/serve.py`): it compiles
the PDF and opens it, or shows the build's errors. Or from the terminal:

```bash
export PATH="$(echo ~/Library/TinyTeX/bin/*):$PATH"
python3 thesis/build.py
```

Either way it needs TinyTeX (LuaLaTeX and biber) with the packages in `texlive-packages.txt`. To install them (about 300 MB, no
admin password), run these in the project folder:

```bash
curl -sL "https://yihui.org/tinytex/install-bin-unix.sh" | sh -s - "$(mktemp -d)" --no-path
~/Library/TinyTeX/bin/*/tlmgr update --self
~/Library/TinyTeX/bin/*/tlmgr install $(grep -v '^#' thesis/texlive-packages.txt)
```
