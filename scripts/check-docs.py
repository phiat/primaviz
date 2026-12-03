#!/usr/bin/env python3
"""Check the doc comments of the public chart functions against their signatures.

A public chart function is one that src/lib.typ imports from src/charts/. For each
one the script checks that

  1. a `///` doc block sits directly above `#let name(`,
  2. every parameter of the signature has a `/// - name (types): ...` line, and
     every such line names a parameter of the signature,
  3. each listed type is a Typst type name, and
  4. for a parameter with a default value written as a literal (auto, none, a
     bool, number, length, ratio, angle, string, colour, array, dictionary,
     content block or closure), the listed types admit that value.

Defaults that are other expressions (a call, a name) are counted and skipped.

Usage: python3 scripts/check-docs.py [-v] [FILE.typ ...]
With no files, every src/charts/*.typ is checked. -v lists the skipped defaults.
Exit status: 0 when nothing is wrong, 1 otherwise. Standard library only.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CHARTS = ROOT / "src" / "charts"

# Type names a doc line may use
TYPES = {
    "any", "auto", "none", "bool", "int", "float", "decimal", "str", "bytes",
    "content", "symbol", "label", "regex", "version", "datetime", "duration",
    "array", "dictionary", "arguments", "function", "type", "module",
    "length", "angle", "ratio", "relative", "fraction", "color", "gradient",
    "tiling", "stroke", "alignment", "direction",
}

COLOR_NAMES = {
    "black", "gray", "silver", "white", "navy", "blue", "aqua", "teal", "eastern",
    "purple", "fuchsia", "maroon", "red", "orange", "yellow", "olive", "green", "lime",
}
COLOR_CALL = re.compile(r"(?:rgb|luma|oklab|oklch|linear-rgb|cmyk|hsl|hsv)\(")
COLOR_CONST = re.compile(r"color\.[\w-]+")

LENGTH_UNITS = "pt|mm|cm|in|em"
NUMBER = r"(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?"


def scan(text, start, stop_at_close):
    """Walk `text` from `start`, tracking strings, comments and brackets.

    Yields (index, char, depth) for every character outside strings and comments.
    Depth is the number of brackets around the character; a bracket itself is at
    the depth outside it. Stops after the bracket that closes the first one when
    `stop_at_close` is set.
    """
    depth = 0
    i = start
    n = len(text)
    while i < n:
        c = text[i]
        if c == '"':
            i += 1
            while i < n and text[i] != '"':
                i += 2 if text[i] == "\\" else 1
            i += 1
            continue
        if text.startswith("//", i):
            while i < n and text[i] != "\n":
                i += 1
            continue
        if text.startswith("/*", i):
            end = text.find("*/", i + 2)
            i = n if end < 0 else end + 2
            continue
        if c in "([{":
            yield i, c, depth
            depth += 1
        elif c in ")]}":
            depth -= 1
            yield i, c, depth
            if stop_at_close and depth == 0:
                return
        else:
            yield i, c, depth
        i += 1


def strip_comments(text):
    """`text` without `//` and `/* */` comments; strings are kept as they are."""
    out, i, n = [], 0, len(text)
    while i < n:
        if text[i] == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            out.append(text[i:j + 1])
            i = j + 1
        elif text.startswith("//", i):
            while i < n and text[i] != "\n":
                i += 1
        elif text.startswith("/*", i):
            end = text.find("*/", i + 2)
            i = n if end < 0 else end + 2
        else:
            out.append(text[i])
            i += 1
    return "".join(out)


def split_top(text, sep):
    """Split `text` at `sep` characters that sit outside brackets, strings and comments."""
    parts, last = [], 0
    for i, c, depth in scan(text, 0, False):
        if c == sep and depth == 0:
            parts.append(text[last:i])
            last = i + 1
    parts.append(text[last:])
    return parts


def top_level_find(text, needle):
    """Index of `needle` at bracket depth 0, or -1."""
    for i, _, depth in scan(text, 0, False):
        if depth == 0 and text.startswith(needle, i):
            return i
    return -1


def parse_signature(text, open_paren):
    """Parameters of the signature whose `(` is at `open_paren`.

    Returns a list of (name, default or None); a sink `..args` is returned as ("..args", None).
    Also returns the index just past the closing `)`.
    """
    end = None
    for i, c, depth in scan(text, open_paren, True):
        if c == ")" and depth == 0:
            end = i
    assert end is not None, "unbalanced parentheses in a signature"
    inner = strip_comments(text[open_paren + 1:end])
    params = []
    for piece in split_top(inner, ","):
        piece = piece.strip()
        if not piece:
            continue
        if piece.startswith(".."):
            params.append((piece, None))
            continue
        colon = top_level_find(piece, ":")
        if colon < 0:
            params.append((piece, None))
        else:
            params.append((piece[:colon].strip(), piece[colon + 1:].strip()))
    return params, end + 1


def classify(expr):
    """Type names a literal default value belongs to, as a set; None for any other expression."""
    e = expr.strip()
    if e == "auto":
        return {"auto"}
    if e == "none":
        return {"none"}
    if e in ("true", "false"):
        return {"bool"}
    if re.fullmatch(r"[+-]?\d+", e):
        return {"int", "float"}  # a float parameter takes an integer literal
    if re.fullmatch(r"[+-]?" + NUMBER, e):
        return {"float"}
    if re.fullmatch(r"[+-]?" + NUMBER + "%", e):
        return {"ratio", "relative"}
    if re.fullmatch(r"[+-]?" + NUMBER + "(" + LENGTH_UNITS + ")", e):
        return {"length", "relative"}
    if re.fullmatch(r"[+-]?" + NUMBER + "(deg|rad)", e):
        return {"angle"}
    if re.fullmatch(r"[+-]?" + NUMBER + "fr", e):
        return {"fraction"}
    if re.fullmatch(r'"(?:[^"\\]|\\.)*"', e):
        return {"str"}
    if e in COLOR_NAMES:
        return {"color"}
    m = COLOR_CALL.match(e)
    if (m and balanced_to_end(e, m.end() - 1)) or COLOR_CONST.fullmatch(e):
        return {"color"}
    if e.startswith("[") and balanced_to_end(e, 0):
        return {"content"}
    if top_level_find(e, "=>") >= 0:
        return {"function"}
    if e.startswith("(") and balanced_to_end(e, 0):
        inner = e[1:-1].strip()
        if not inner:
            return {"array"}
        if top_level_find(inner, ":") >= 0:
            return {"dictionary"}
        if len(split_top(inner, ",")) > 1:
            return {"array"}
        return classify(inner)
    return None


def balanced_to_end(text, open_index):
    """True when the bracket at `open_index` closes at the last character of `text`."""
    for i, c, depth in scan(text, open_index, True):
        if depth == 0 and c in ")]}":
            return i == len(text) - 1
    return False


def admits(types, default_kinds):
    """Whether the listed `types` include one of the kinds a default value belongs to."""
    return bool(set(types) & default_kinds) or "any" in types


def rel(path):
    """`path` relative to the repository root when it is inside it."""
    try:
        return path.relative_to(ROOT)
    except ValueError:
        return path


def public_names():
    """Map of chart file name to the names src/lib.typ imports from it."""
    names = {}
    for line in (ROOT / "src" / "lib.typ").read_text().splitlines():
        m = re.match(r'#import "charts/([\w-]+)\.typ":\s*(.+)$', line)
        if m:
            names[m.group(1) + ".typ"] = [n.split(" as ")[0].strip() for n in m.group(2).split(",")]
    return names


DOC_LINE = re.compile(r"/// - (\S+) \(([^)]*)\):(?:\s|$)")


def doc_block(lines, def_line):
    """Doc lines directly above line index `def_line`, top to bottom, with their 1-based line numbers."""
    k = def_line - 1
    block = []
    while k >= 0 and lines[k].startswith("///"):
        block.append((k + 1, lines[k]))
        k -= 1
    return block[::-1]


def check_function(path, lines, name, def_line, params, problems, skipped):
    """Append the problems of one function to `problems`; return the number of defaults checked.

    A problem is (file, 1-based line, message).
    """
    file = str(rel(path))
    block = doc_block(lines, def_line)
    if not block:
        problems.append((file, def_line + 1, f"{name}: no doc comment"))
        return 0

    docs = {}
    for number, text in block:
        if not text.startswith("/// - "):
            continue
        m = DOC_LINE.match(text)
        if not m:
            problems.append((file, number, f"{name}: parameter line is not `/// - name (types): ...`"))
            continue
        pname, listed = m.group(1), [t.strip() for t in m.group(2).split(",")]
        if pname in docs:
            problems.append((file, number, f"{name}: parameter `{pname}` is documented twice"))
        docs[pname] = (number, listed)
        for t in listed:
            if t not in TYPES:
                problems.append((file, number, f"{name}({pname}): `{t}` is not a Typst type name"))

    names = [p for p, _ in params if not p.startswith("..")]
    sinks = [p[2:] for p, _ in params if p.startswith("..")]
    for p in names:
        if p not in docs:
            problems.append((file, def_line + 1, f"{name}: parameter `{p}` has no `/// - {p} (types): ...` line"))
    for p, (number, _) in docs.items():
        if p not in names and p not in sinks:
            problems.append((file, number, f"{name}: documents `{p}`, which is not a parameter"))

    checked = 0
    for p, default in params:
        if default is None or p.startswith("..") or p not in docs:
            continue
        kinds = classify(default)
        number, listed = docs[p]
        if kinds is None:
            skipped.append(f"{file}:{def_line + 1}: {name}({p}): {default}")
            continue
        checked += 1
        if not admits(listed, kinds):
            needs = " or ".join(sorted(kinds))
            problems.append((file, number, f"{name}({p}): default `{default}` needs {needs}, listed: {', '.join(listed)}"))
    return checked


def function_starts(text):
    """Map of function name to (line index, offset of its opening parenthesis) for each top-level `#let name(`."""
    starts = {}
    line_start = 0
    for idx, line in enumerate(text.split("\n")):
        m = re.match(r"#let ([A-Za-z][\w-]*)\(", line)
        if m:
            starts[m.group(1)] = (idx, line_start + m.end() - 1)
        line_start += len(line) + 1
    return starts


def main(argv):
    verbose = "-v" in argv
    files = [Path(a).resolve() for a in argv if a != "-v"] or sorted(CHARTS.glob("*.typ"))
    public = public_names()
    problems, skipped = [], []
    functions = parameters = checked = 0

    for path in files:
        text = path.read_text()
        lines = text.split("\n")
        starts = function_starts(text)
        for name in public.get(path.name, []):
            if name not in starts:
                problems.append((str(rel(path)), 1, f"{name}: imported by src/lib.typ, but no `#let {name}(` here"))
                continue
            idx, offset = starts[name]
            params, _ = parse_signature(text, offset)
            functions += 1
            parameters += len([p for p, _ in params if not p.startswith("..")])
            checked += check_function(path, lines, name, idx, params, problems, skipped)

    if verbose:
        for s in skipped:
            print("skipped:", s)
    for file, line, message in sorted(problems):
        print(f"{file}:{line}: {message}")
    print(
        f"{functions} public functions, {parameters} parameters, {checked} literal defaults checked, "
        f"{len(skipped)} expression defaults skipped, {len(problems)} problems"
    )
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
