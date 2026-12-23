"""Make public/whitepaper/alif-whitepaper.pdf from content/whitepaper.md."""
import base64, pathlib
import markdown
from playwright.sync_api import sync_playwright
R = pathlib.Path(__file__).parent
font = base64.b64encode(next((R / "node_modules/@fontsource-variable/schibsted-grotesk/files").glob("*latin-wght-normal.woff2")).read_bytes()).decode()
logo = (R / "public/brand/alif-logo.svg").read_text()
body = markdown.markdown((R / "content/whitepaper.md").read_text(), extensions=["tables", "sane_lists"])
css = """@font-face{font-family:SG;src:url(data:font/woff2;base64,%s);font-weight:400 900}
body{font:11pt/1.5 SG,sans-serif;color:#1b2233;margin:0}h1{font-size:30pt;line-height:1.1;margin:14pt 0 4pt;letter-spacing:-.5pt}h2{font-size:17pt;margin:24pt 0 6pt;line-height:1.2;break-after:avoid}h3{font-size:12.5pt;margin:15pt 0 4pt;break-after:avoid}
p{margin:0 0 8pt;orphans:3;widows:3}ul,ol{margin:0 0 9pt;padding-left:17pt}li{margin-bottom:4pt}a{color:#0b6570}table{border-collapse:collapse;width:100%%;margin:6pt 0 12pt;font-size:10pt;line-height:1.4}th,td{text-align:left;vertical-align:top;padding:5pt 10pt 5pt 0;border-bottom:.6pt solid #c4cad8}tr{break-inside:avoid}thead{display:table-header-group}td a{font-size:9.5pt}
svg{width:58pt;height:58pt}.d{color:#4a5468;margin-bottom:18pt}""" % font
html = f"<!doctype html><html lang=en><head><meta charset=utf-8><title>ALIF whitepaper</title><style>{css}</style></head><body>{logo}<h1>ALIF whitepaper</h1><p class=d>Public draft, December 24, 2026. Latest version: <a href='https://alif.avyron.cloud/whitepaper/'>alif.avyron.cloud/whitepaper</a></p>{body}</body></html>"
foot = "<div style='font:8pt sans-serif;color:#4a5468;width:100%;padding:0 20mm;display:flex;justify-content:space-between'><span>ALIF whitepaper, public draft</span><span>Page <span class=pageNumber></span> of <span class=totalPages></span></span></div>"
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(); g.set_content(html); g.evaluate("document.fonts.ready")
    g.pdf(path=str(R / "public/whitepaper/alif-whitepaper.pdf"), format="A4", print_background=True, tagged=True, outline=True, display_header_footer=True, header_template="<span></span>", footer_template=foot, margin={"top": "20mm", "bottom": "22mm", "left": "20mm", "right": "20mm"}); b.close()
