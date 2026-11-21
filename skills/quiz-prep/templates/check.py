"""Key checker for <assessment>-mock-<x>.  Copy beside the mock as <assessment>-mock-<x>-check.py.

1. Recomputes every key exactly (Fractions / sympy) and asserts the key file states the same value.
2. Asserts every cited PDF and every pop-up page image used by the HTML pages in this folder exists.
3. Asserts answer-box ids (section data-id + part data-part) are unique, so saved progress cannot collide.

Run:  python3 <assessment>-mock-<x>-check.py     (exit code non-zero on any problem)
"""
import re
import sys
from fractions import Fraction as F
from pathlib import Path

HERE = Path(__file__).resolve().parent
KEY_MD = HERE / (Path(__file__).stem.removesuffix("-check") + ".md")


def compute():
    """Independent re-derivation of every key.  Replace the example."""
    k = {}
    k["q1a"] = F(1, 2) + F(5, 6)          # example: 4/3
    return k


def fmt(v):
    return f"{v.numerator}/{v.denominator}" if isinstance(v, F) and v.denominator != 1 else str(v)


errors = []

# 1. keys: the .md must state each recomputed value as  `q1a = <value>`
keys = compute()
md = KEY_MD.read_text(encoding="utf-8") if KEY_MD.exists() else ""
if not md:
    errors.append(f"missing key file {KEY_MD.name}")
for name, val in keys.items():
    if not re.search(rf"\b{name}\s*=\s*{re.escape(fmt(val))}(?![\d/])", md):
        errors.append(f"{KEY_MD.name}: expected `{name} = {fmt(val)}`")

# 2 + 3. every HTML page in this folder
for page in HERE.glob("*.html"):
    html = page.read_text(encoding="utf-8")
    pages_dir = re.search(r"PAGES_DIR\s*=\s*'([^']*)'", html)
    pages_dir = pages_dir.group(1) if pages_dir else ""
    for href in re.findall(r'href="([^"#]+\.pdf)(?:#[^"]*)?"', html):
        if "<" not in href and not (HERE / href).resolve().exists():
            errors.append(f"{page.name}: missing PDF {href}")
    for stem, ranges in re.findall(r'data-pages="([^":]+):([^"]+)"', html):
        if "<" in stem:
            continue
        for r in ranges.split(","):
            a, _, b = r.partition("-")
            for n in range(int(a), int(b or a) + 1):
                img = HERE / pages_dir / f"{stem}-p{n:03d}.jpg"
                if not img.exists():
                    errors.append(f"{page.name}: missing page image {img.relative_to(HERE)}")
    ids = []
    for sid, body in re.findall(r'<section class="q" data-id="([^"]+)"[^>]*>(.*?)</section>', html, re.S):
        ids += [sid + p for p in re.findall(r'class="part" data-part="([^"]+)"', body)]
    dup = {i for i in ids if ids.count(i) > 1}
    if dup:
        errors.append(f"{page.name}: duplicate answer ids {sorted(dup)}")

for name, val in keys.items():
    print(f"{name} = {fmt(val)}")
if errors:
    print("\n".join("FAIL " + e for e in errors), file=sys.stderr)
    sys.exit(1)
print("all keys and citations ok")
