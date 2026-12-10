#!/usr/bin/env python3
"""
Build script to compile docs/memoria/memoria.typ into:
  - docs/memoria/memoria.html (via Typst 0.15 HTML export)
  - docs/memoria/memoria.pdf  (via Typst PDF export)
  - docs/memoria/memoria.md   (clean GitHub-Flavored Markdown export)
"""

from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
MEM_DIR = ROOT / "docs" / "memoria"
TYP_PATH = MEM_DIR / "memoria.typ"
HTML_PATH = MEM_DIR / "memoria.html"
PDF_PATH = MEM_DIR / "memoria.pdf"
MD_PATH = MEM_DIR / "memoria.md"


def run_typst():
    cmd_html = [
        "typst",
        "compile",
        "--features",
        "html",
        "--format",
        "html",
        "--pretty",
        "--root",
        str(ROOT),
        str(TYP_PATH),
        str(HTML_PATH),
    ]
    print("Running:", " ".join(cmd_html))
    res_html = subprocess.run(cmd_html, capture_output=True, text=True, encoding="utf-8")
    if res_html.returncode != 0:
        print(res_html.stderr, file=sys.stderr)
        sys.exit(res_html.returncode)
    if res_html.stderr:
        print(res_html.stderr)

    cmd_pdf = [
        "typst",
        "compile",
        "--root",
        str(ROOT),
        str(TYP_PATH),
        str(PDF_PATH),
    ]
    print("Running:", " ".join(cmd_pdf))
    res_pdf = subprocess.run(cmd_pdf, capture_output=True, text=True, encoding="utf-8")
    if res_pdf.returncode != 0:
        print(res_pdf.stderr, file=sys.stderr)
        sys.exit(res_pdf.returncode)
    if res_pdf.stderr:
        print(res_pdf.stderr)


def extract_typst_blocks(text: str) -> str:
    """Convert the Typst thesis document into clean GitHub-Flavored Markdown."""
    # Strip leading comments and setup blocks up to Resumen
    lines = text.splitlines()
    out = [
        "# Plantilla `parallel_for` heterogénea implementada en Intel oneAPI",
        "",
        "> *Intel oneAPI implementation of a heterogeneous `parallel_for` template*",
        ">",
        "> **Autor:** Juan Pedro Domínguez Berdún · **Tutor:** Rafael Asenjo Plaza  ",
        "> **Centro:** E.T.S. de Ingeniería Informática · Departamento de Arquitectura de Computadores · Universidad de Málaga  ",
        "> **Fecha:** Febrero / Junio 2021",
        "",
        "> _Dedicatoria: A mi familia y a Sara por apoyarme todo el tiempo mientras hacía este proyecto._",
        "",
        "---",
        "",
    ]

    # Find start of Resumen
    start_idx = 0
    for i, line in enumerate(lines):
        if line.strip().startswith("#heading(numbering: none)[Resumen]"):
            start_idx = i
            break

    i = start_idx
    in_code = False
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        if stripped.startswith("```"):
            in_code = not in_code
            out.append(line)
            i += 1
            continue

        if in_code:
            out.append(line)
            i += 1
            continue

        # Skip Typst pagebreak / context blocks / outline
        if stripped.startswith("#context"):
            depth = line.count("{") - line.count("}")
            i += 1
            while i < len(lines) and depth > 0:
                depth += lines[i].count("{") - lines[i].count("}")
                i += 1
            continue

        if stripped.startswith("#outline("):
            i += 1
            continue

        # #heading(numbering: none)[Title]
        m_head = re.match(r"^#heading\(numbering:\s*none\)\[(.+)\]$", stripped)
        if m_head:
            out.append(f"## {m_head.group(1)}")
            out.append("")
            i += 1
            continue

        # #figure(...)
        if stripped.startswith("#figure("):
            block_lines = [line]
            paren_depth = line.count("(") - line.count(")")
            i += 1
            while i < len(lines) and paren_depth > 0:
                block_lines.append(lines[i])
                paren_depth += lines[i].count("(") - lines[i].count(")")
                i += 1
            block = "\n".join(block_lines)

            # Extract caption
            cap_m = re.search(r"caption:\s*\[(.*?)\](?:,|\s*\))", block, re.S)
            caption = cap_m.group(1).strip() if cap_m else ""
            caption = caption.replace("_", "*")

            # Image figure
            img_m = re.search(r'image\("([^"]+)"', block)
            if img_m:
                img_path = img_m.group(1)
                out.append(f"![{caption}]({img_path})")
                if caption:
                    out.append(f"*{caption}*")
                out.append("")
                continue

            # Table figure
            if "table(" in block:
                rows = re.findall(r"\[([^\[\]]*)\]", block)
                # Separate caption brackets if captured at end
                col_m = re.search(r"columns:\s*\(([^)]+)\)", block)
                ncols = len(col_m.group(1).split(",")) if col_m else 0
                if ncols > 0:
                    # Remove the last bracket group if it's the caption
                    if cap_m:
                        # Find cells only inside table(...)
                        tbl_start = block.find("table(")
                        tbl_end = block.find("caption:")
                        tbl_sub = block[tbl_start:tbl_end] if tbl_end != -1 else block[tbl_start:]
                        cells = re.findall(r"\[([^\[\]]*)\]", tbl_sub)
                    else:
                        cells = rows
                    if cells and len(cells) >= ncols:
                        header = cells[:ncols]
                        out.append("| " + " | ".join(c.replace("*", "**") for c in header) + " |")
                        out.append("| " + " | ".join(["---"] * ncols) + " |")
                        for r in range(ncols, len(cells), ncols):
                            row_cells = cells[r : r + ncols]
                            if len(row_cells) == ncols:
                                out.append("| " + " | ".join(row_cells) + " |")
                        if caption:
                            out.append("")
                            out.append(f"*{caption}*")
                        out.append("")
                continue

        # Standard Typst headings: =, ==, ===
        m_h = re.match(r"^(=+)\s+(.+)$", stripped)
        if m_h:
            level = len(m_h.group(1)) + 1  # = becomes ##
            out.append(f"{'#' * level} {m_h.group(2)}")
            out.append("")
            i += 1
            continue

        # Ordered list (+ item) -> 1. item
        if stripped.startswith("+ "):
            converted = "1. " + stripped[2:]
            out.append(convert_inline(converted))
            i += 1
            continue

        # Bullet list (- item)
        if stripped.startswith("- "):
            out.append(convert_inline(line))
            i += 1
            continue

        # Ignore comment lines
        if stripped.startswith("//"):
            i += 1
            continue

        out.append(convert_inline(line))
        i += 1

    md_text = "\n".join(out)
    md_text = re.sub(r"\n{3,}", "\n\n", md_text).strip() + "\n"
    MD_PATH.write_text(md_text, encoding="utf-8")
    print(f"Wrote {MD_PATH} ({len(md_text)} chars)")


def convert_inline(s: str) -> str:
    # Protect inline code spans
    parts = re.split(r"(`[^`]+`)", s)
    for idx in range(0, len(parts), 2):
        seg = parts[idx]
        # Typst math: $f(x) = a dot ln(x) + b$
        seg = seg.replace("$f(x) = a dot ln(x) + b$", "$f(x) = a \\cdot \\ln(x) + b$")
        # Typst bold *text* -> **text** (only when bounded cleanly)
        seg = re.sub(r"(?<!\*)\*([^\*\n]+?)\*(?!\*)", r"**\1**", seg)
        # Typst italic _text_ -> *text* (only outside words)
        seg = re.sub(r"(?<![A-Za-z0-9_])_([^_\n]+?)_(?![A-Za-z0-9_])", r"*\1*", seg)
        parts[idx] = seg
    return "".join(parts)


if __name__ == "__main__":
    run_typst()
    typ_content = TYP_PATH.read_text(encoding="utf-8")
    extract_typst_blocks(typ_content)
