# Agreement Machinery

The site reads LaTeX directly: every page is converted from a `.tex` file in the browser when it loads, so there is no build step.

## Preview locally

```bash
python3 site/serve.py
```

Then open http://localhost:8765. The page has to be served over http; opening `index.html` as a file won't work. Reload after editing a `.tex` file. In the local preview, **Read as PDF** compiles the PDF edition on your Mac first, so it's always up to date (see [../thesis/README.md](../thesis/README.md) for the LaTeX it needs).

## Where things live

| File | What it is |
| --- | --- |
| `content/manifest.json` | the categories, the Supabase connection for reader notes, and `redirects` (old page addresses → current ones) |
| `content/macros.tex` | your preamble. Every `\newcommand` here is expanded exactly as LaTeX would, and macros in this file override the site's built-ins |
| `content/refs.bib` | The Bibliography (natbib-style `\citet`, `\citep`, `\citealt`, `\citeyear`, …) |
| `content/summaries/<key>.tex` | The Encyclopedia: your summary of each reading in `refs.bib`, one file per bib key. A missing or empty file shows as "no summary yet". Put the TL;DR in `\begin{abstract}…\end{abstract}`; images go in `content/images/` and are included with `\includegraphics[width=0.6\linewidth]{images/…}` |
| `content/chapters/` | the book: `abstract.tex`, then one numbered folder per chapter holding its sections (see **The book's structure** below) |

## The book's structure

Everything about the book's structure comes from the folders and file names in `content/chapters/`:

```
chapters/
  abstract.tex                               the abstract (first on the site; its own page before the title page in the PDF)
  1_Introduction/                            chapter 1, "Introduction"
    0.tex                                    the chapter's opening text, before its first section (may stay empty)
    1_Agreement as a local phenomenon.tex    section 1.1, "Agreement as a local phenomenon"
    2_Tier-based strict locality.tex         section 1.2
  2_The Labelling Algorithm/
    …
```

- The **number** before the underscore sets the order. Numbers sort as numbers (10 comes after 9), and gaps are fine: sections are numbered 2.1, 2.2, … in order, whatever the file numbers are.
- The rest of the name is the **title**, exactly as written: capitals, hyphens and spaces included. There's no separate title line, so a title and its file name can't disagree. To retitle a section, rename its file.
- A section's **web address** is its title in lower case with dashes (`#tier-based-strict-locality`), and readers' notes are attached to it. If you rename a section and want old links and notes to follow it, add `"old-address": "new-address"` to `"redirects"` in `manifest.json`.
- A chapter's **`0.tex`** becomes a page of its own ("Chapter 3") only once it has text in it.
- To **add a section**, create e.g. `3_Initial case studies/4_Some new study.tex`. To **add a chapter**, create a folder like `10_Afterword/`.
- **Anything without a number** (stray files or folders in `chapters/`) isn't in the book; `content/unpublished/` is the place for drafts.

The website reads the outline from `content/chapters/index.json`, which `site/pages.py` writes. The preview server and GitHub write it for you, so you never need to edit it.

## Metadata blocks

A section can start with `%%` lines (comments, so the file still compiles). The only one used is its category, for the sidebar's By Category view:

```latex
%% category: theories          % definitions | properties | phenomena | theories | misc
```

A page's synopsis is its `abstract` environment. A `\label` placed before the first `\section` labels the page itself, so `\ref{ch:agree}` prints its number, e.g. "2.3". A `\section` inside a page is numbered 2.3.1 (it becomes a `\subsection` in the PDF).

A page with no body shows up as "not drafted" in the sidebar.

## What's understood

* **Examples (expex):** `\ex … \xe`, `\pex \a … \a … \xe`, judgments (`*`, `?`, `??`, `\#`, `\%`, `\ljudge{}`), `\hfill` annotations, `\noexno`.
* **Glosses:** `\begingl \gla … // \glb … // \glc … // \glft … // \endgl`.
* **References:**
  * labels and refs: `\dref`/`\deftagex`, `\label`, `\gref[a]{…}`, `\ref`, `\Cref`;
  * relative examples: `\Next[a]`, `\Last`, `\NNext`, `\LLast[c]`, `\LLLast`. These work across chapters ("(1a) of Chapter 4") and show a hover preview.
* **Trees (forest):** `\\` stacks a realization under its node with no connecting line. Also supported: `roof`, `draw`, `name=`, `for tree={s sep, l sep}`, and `\draw … to[out=,in=,looseness=] node[…]{…} (…)` between named nodes, including `[xshift,yshift]` coordinates and scopes.
* **TikZ:**
  * nodes, including `draw` and `circle`;
  * paths: `--`, `to[…]`, `edge[bend left]`, `rectangle`, `circle`, `++`/`+` offsets, anchors;
  * styles: arrows, `dashed`/`dotted`, colours, line widths, `pattern=north east lines`, `.style` definitions.
* **pstricks:** `\rnode` with `\ncbar` / `\ncline` / `\nccurve` and `\ncput*`, drawn over the example.
* **Layout:** `multicols` with `\columnbreak`, and `paracol` with `\columnratio` and `\switchcolumn`.
* **Notes:** `\footnote` becomes a numbered margin note; `\comment`, `\todo`, `\marginpar` become margin comments.
* **Shorthands:**
  * `\headchain{ C (you) [*T *Aux Vc]{should} [V]{eat} }` draws head-chain diagrams (notation explained in `macros.tex`);
  * `\feat{…}` prints a small feature line under a tree node.

Anything the converter doesn't recognise is shown in red in the page and listed in the browser console under "LaTeX: n warnings". Nothing fails silently.
