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

# The page's flat score headers as a topic row over a detail row.
VULNS = "Vulnerabilities (40 real, 40 safe)"
TOPICS = {"score^2*s/h": ("score^2*s/h", "best"), "score^2*s/h 1x": ("score^2*s/h", "1x"),
          "Sessions/h": ("Sessions/h", "best"), "Sessions/h 1x": ("Sessions/h", "1x"),
          "Vuln score [95% CI]": (VULNS, "Score [95% CI]"),
          "Vulns found": (VULNS, "Found"), "False alarms": (VULNS, "False")}


def plain(text: str) -> str:
    return text.replace("`", "").replace("**", "")


def table(rows: list[str]) -> list[str]:
    """A markdown table aligned in columns, numeric ones to the right."""
    cells = [[plain(cell.strip()) for cell in row.strip().strip("|").split("|")]
             for row in rows]
    header, align, body = cells[0], cells[1], cells[2:]
    topics = None
    if "Vulns found" in header:
        # A full set's count needs no "/40": the topic states it.
        body = [[cell.removesuffix("/40") for cell in row] for row in body]
        topics = [TOPICS.get(cell, (cell, ""))[0] for cell in header]
        header = [TOPICS.get(cell, (cell, ""))[1] for cell in header]
    widths = [max(len(row[i]) for row in (header, *body)) for i in range(len(header))]
    if topics:
        # A topic wider than its columns widens the last of them.
        for i, topic in enumerate(topics):
            if topics[i + 1:i + 2] != [topic]:
                first = topics.index(topic)
                span = sum(widths[first:i + 1]) + 2 * (i - first)
                widths[i] += max(0, len(topic) - span)
    rule = ["-" * width for width in widths]
    lines = ["  ".join(cell.rjust(width) if mark.endswith(":") else cell.ljust(width)
                       for cell, width, mark in zip(row, widths, align)).rstrip()
             for row in (header, rule, *body)]
    if topics:
        top, start = "", 0
        for i, (topic, width) in enumerate(zip(topics, widths)):
            if i == 0 or topics[i - 1] != topic:
                top = top.ljust(start) + topic
            start += width + 2
        lines.insert(0, top)
    return lines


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
