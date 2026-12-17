"""Print one hardware's usage picks, audit ranking and interactive profiles.

Reads the rendered page docs/hardware/<slug>.md, which make test keeps
current with its record, and prints those tables for a terminal: collapsed
detail tables dropped, columns aligned. The slug defaults to this Mac's.

    python3 docs/hardware/show.py [SLUG]
"""

from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
SHOWN = ("picks", "audit", "interactive")
MARKER = re.compile(r"<!-- results:(\w+) -->\n(.*?)<!-- /results:\1 -->", re.S)


def slug(brand: str, memsize: int) -> str:
    """A page slug from the chip name and the unified memory in bytes."""
    return f"{'-'.join(brand.lower().split())}-{memsize // 2**30}gb"


def this_hardware() -> str:
    done = subprocess.run(["sysctl", "-n", "machdep.cpu.brand_string", "hw.memsize"],
                          capture_output=True, text=True, check=False)
    if done.returncode:
        sys.exit("cannot read this machine's chip and memory; set HARDWARE=<slug>")
    brand, memsize = done.stdout.splitlines()
    return slug(brand, int(memsize))


def plain(text: str) -> str:
    return text.replace("`", "").replace("**", "")


def table(rows: list[str]) -> list[str]:
    """A markdown table aligned in columns, numeric ones to the right."""
    cells = [[plain(cell.strip()) for cell in row.strip().strip("|").split("|")]
             for row in rows]
    header, align, body = cells[0], cells[1], cells[2:]
    widths = [max(len(row[i]) for row in (header, *body)) for i in range(len(header))]
    rule = ["-" * width for width in widths]
    return ["  ".join(cell.rjust(width) if mark.endswith(":") else cell.ljust(width)
                      for cell, width, mark in zip(row, widths, align)).rstrip()
            for row in (header, rule, *body)]


def section(text: str) -> list[str]:
    """One rendered section without its <details> blocks, tables aligned."""
    out, rows, folded = [], [], False
    for line in [*text.splitlines(), ""]:
        if line == "<details>" or folded:
            folded = line != "</details>"
            continue
        if line.startswith("|"):
            rows.append(line)
            continue
        if rows:
            out += table(rows)
            rows = []
        if line or (out and out[-1]):
            out.append(plain(line))
    return out


def show(text: str) -> list[str]:
    out = [text.splitlines()[0].lstrip("# ")]
    for match in MARKER.finditer(text):
        if match.group(1) in SHOWN:
            start = text.rfind("\n## ", 0, match.start()) + 4
            out += ["", text[start:text.index("\n", start)], "", *section(match.group(2))]
    return [line for index, line in enumerate(out) if line or out[index - 1]]


def main(argv: list[str]) -> None:
    name = argv[0] if argv and argv[0] else this_hardware()
    path = HERE / f"{name}.md"
    if not path.exists():
        known = ", ".join(sorted(page.stem for page in HERE.glob("*.md")))
        sys.exit(f"no results page for {name}; measured hardware: {known}\n"
                 "set HARDWARE=<slug> to show one of them")
    print("\n".join(show(path.read_text())).rstrip())


if __name__ == "__main__":
    main(sys.argv[1:])
