"""Build PUP-branded DOCX + PDF for each markdown deliverable.

Needs pandoc and LibreOffice (soffice). Usage: python3 tools/build_docs.py [template.docx]
"""
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
OUT = ROOT / "submission"
TEMPLATE = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "tools" / "pup_template.docx"

# Fill these in, then rebuild.
SECTION = "BSCPE 4-4"
GROUP = "____"
MEMBERS = "____"

MAROON = "800000"
FONT = "Century Gothic"


def patched_styles(tmp: Path) -> bytes:
    """Pandoc's default styles, restyled to the PUP letterhead look."""
    ref = tmp / "pandoc_ref.docx"
    subprocess.run(["pandoc", "-o", ref, "--print-default-data-file", "reference.docx"], check=True)
    s = zipfile.ZipFile(ref).read("word/styles.xml").decode()

    fonts = f'<w:rFonts w:ascii="{FONT}" w:hAnsi="{FONT}" w:eastAsia="{FONT}" w:cs="{FONT}" />'
    s = re.sub(r'<w:rFonts[^>]*Theme[^>]*/>', fonts, s, flags=re.S)
    s = re.sub(r'w:color w:val="(0F4761|365F91|4F81BD)"[^/]*/>', f'w:color w:val="{MAROON}" />', s)
    s = s.replace('<w:spacing w:after="200" />', '<w:spacing w:after="0" />', 1)  # keeps the letterhead footer tight
    s = re.sub(r'(w:styleId="VerbatimChar".*?)<w:rFonts[^>]*/>\s*<w:sz w:val="22" />',
               r'\1<w:rFonts w:ascii="Courier New" w:hAnsi="Courier New" /><w:sz w:val="18" />', s, count=1, flags=re.S)
    s = s.replace('<w:sz w:val="24" />\n        <w:szCs w:val="24" />',
                  '<w:sz w:val="21" />\n        <w:szCs w:val="21" />', 1)

    def restyle(style_id, fn):
        nonlocal s
        m = re.search(rf'<w:style [^>]*w:styleId="{style_id}".*?</w:style>', s, re.S)
        s = s[:m.start()] + fn(m.group(0)) + s[m.end():]

    for sid, size in (("Title", 36), ("Heading1", 30), ("Heading2", 25), ("Heading3", 22)):
        restyle(sid, lambda x, n=size: re.sub(r'w:val="\d+" />(\s*<w:szCs) w:val="\d+"',
                                              rf'w:val="{n}" />\1 w:val="{n}"', x))
    restyle("Compact", lambda x: x.replace(
        "</w:style>", '<w:rPr><w:sz w:val="19" /><w:szCs w:val="19" /></w:rPr></w:style>'))
    border = "".join(f'<w:{b} w:val="single" w:sz="4" w:space="0" w:color="808080"/>'
                     for b in ("top", "left", "bottom", "right", "insideH", "insideV"))
    restyle("Table", lambda x: x.replace("<w:tblInd", f"<w:tblBorders>{border}</w:tblBorders><w:tblInd"))
    return s.encode()


def make_reference(tmp: Path) -> Path:
    """Letterhead template (header, footer, page size) with patched styles."""
    ref = tmp / "pup_ref.docx"
    styles = patched_styles(tmp)
    with zipfile.ZipFile(TEMPLATE) as src, zipfile.ZipFile(ref, "w", zipfile.ZIP_DEFLATED) as dst:
        for item in src.infolist():
            data = styles if item.filename == "word/styles.xml" else src.read(item)
            dst.writestr(item, data)
    return ref


def preprocess(md: str) -> str:
    md = re.sub(r"<u>(.*?)</u>", r"[\1]{.underline}", md)
    images = iter(["erd_core.png", "erd_extended.png"])
    md = re.sub(r"```mermaid.*?```", lambda _: f"![]({next(images)}){{height=7.4in}}", md, flags=re.S)
    md = re.sub(r"^Render to PNG:.*\n", "", md, flags=re.M)
    # Byline under the first H1.
    byline = f"\n**Section:** {SECTION} | **Group No.:** {GROUP} | **Members:** {MEMBERS}\n"
    return re.sub(r"^(# .*)$", lambda m: m.group(1) + "\n" + byline, md, count=1, flags=re.M)


def main():
    (OUT / "docx").mkdir(parents=True, exist_ok=True)
    (OUT / "pdf").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as t:
        tmp = Path(t)
        ref = make_reference(tmp)
        for md_path in sorted(DOCS.glob("*.md")):
            src = tmp / md_path.name
            src.write_text(preprocess(md_path.read_text()))
            docx = OUT / "docx" / f"{md_path.stem}.docx"
            subprocess.run(["pandoc", src, "-f", "markdown-implicit_figures+lists_without_preceding_blankline", "--reference-doc", ref,
                            "--resource-path", DOCS, "-o", docx], check=True)
            subprocess.run(["soffice", "--headless", "--convert-to", "pdf", "--outdir", OUT / "pdf", docx],
                           check=True, capture_output=True)
            print("built", docx.with_suffix(".pdf").name)


if __name__ == "__main__":
    main()
