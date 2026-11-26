"""The book's structure, read from the files in content/chapters/:

    chapters/
      abstract.tex                              the abstract (before the title page in the PDF)
      1_Introduction/                           chapter 1, titled "Introduction"
        0.tex                                   the chapter's opening text, before its first section (may be empty)
        1_Agreement as a local phenomenon.tex   section 1.1, titled "Agreement as a local phenomenon"
        2_Tier-based strict locality.tex        section 1.2
      2_The Labelling Algorithm/
        …

The number before the underscore sets the order (numbers sort as numbers, so 10 comes after 9) and the
rest of the name is the title, exactly as written, so a title and its file name can never disagree.
A section's web address (#tier-based-strict-locality) is its title in lower case with dashes; readers'
notes are attached to that address. Anything else in chapters/ (files or folders without a number) is
not part of the book.

    python3 site/pages.py      writes content/chapters/index.json, the outline the website reads
                               (the preview server and the GitHub workflow do this for you)
"""
import json, os, re, sys, unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
CHAPTERS = os.path.join(HERE, "content", "chapters")
NUMBERED = re.compile(r"^(\d+)_(.+?)(\.tex)?$")


def slug(title):
    """'Probe-Goal Agree' -> 'probe-goal-agree' (accents dropped: 'Tsez' stays 'tsez', 'é' -> 'e')."""
    t = unicodedata.normalize("NFKD", title).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", t.lower()).strip("-")


def outline(chapters_dir=CHAPTERS):
    """{"abstract": path or None, "parts": [{"n", "title", "id", "intro", "pages": [{"n", "title", "id", "file"}]}]}
    with every path relative to chapters_dir."""
    out = {"abstract": "abstract.tex" if os.path.exists(os.path.join(chapters_dir, "abstract.tex")) else None, "parts": []}
    folders = []
    for d in os.listdir(chapters_dir):
        m = NUMBERED.match(d)
        if m and not m.group(3) and os.path.isdir(os.path.join(chapters_dir, d)):
            folders.append((int(m.group(1)), m.group(2), d))
    for num, title, d in sorted(folders):
        files = []
        for f in os.listdir(os.path.join(chapters_dir, d)):
            m = NUMBERED.match(f)
            if m and m.group(3) and m.group(1) != "0":
                files.append((int(m.group(1)), m.group(2), f))
        intro = os.path.join(d, "0.tex")
        out["parts"].append({
            "n": num, "title": title, "id": slug(title),
            "intro": intro if os.path.exists(os.path.join(chapters_dir, intro)) else None,
            "pages": [{"n": n, "title": t, "id": slug(t), "file": os.path.join(d, f)} for n, t, f in sorted(files)],
        })
    return out


def problems(o):
    """Two sections whose titles make the same address, or two files with the same number."""
    out, seen = [], {}
    for p in o["parts"]:
        nums = {}
        for pg in p["pages"]:
            if pg["n"] in nums:
                out.append(f"'{nums[pg['n']]}' and '{pg['file']}' have the same number")
            nums[pg["n"]] = pg["file"]
            if pg["id"] in seen:
                out.append(f"'{seen[pg['id']]}' and '{pg['file']}' have the same title")
            seen[pg["id"]] = pg["file"]
    return out


if __name__ == "__main__":
    o = outline()
    for p in problems(o):
        print("warning:", p, file=sys.stderr)
    with open(os.path.join(CHAPTERS, "index.json"), "w") as fh:
        json.dump(o, fh, indent=1, ensure_ascii=False)
    print(f"{sum(len(p['pages']) for p in o['parts'])} sections in {len(o['parts'])} chapters listed in content/chapters/index.json")
