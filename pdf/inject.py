"""PDF 내보내기용 임시 사이트 복사본에 인쇄 스타일과 주소 줄을 넣습니다. (원본 site/ 는 건드리지 않음)"""
import sys, pathlib

BASE = "https://junhui.13-209-214-185.nip.io"
root = pathlib.Path(sys.argv[1])

def inject(name, css, anchor, line, before):
    p = root / name
    s = p.read_text(encoding="utf-8")
    assert s.count("</head>") == 1 and s.count(anchor) == 1, f"{name}: 주입 위치를 찾지 못했습니다 ({anchor!r})"
    s = s.replace("</head>", f'<link rel="stylesheet" href="{css}" />\n</head>')
    s = s.replace(anchor, line + "\n" + anchor if before else anchor + "\n" + line)
    p.write_text(s, encoding="utf-8")

inject("index.html", "print-main.css",
       '<p class="tagline" id="tagline"></p>',
       f'<p class="print-only print-url mono">🔗 {BASE} · github.com/httpJun · corkdwnsgml@naver.com</p>', before=False)
for n in (1, 2):
    inject(f"project{n}.html", "print-project.css",
           f'<p class="eyebrow mono">// Project 0{n}</p>',
           f'<p class="print-only print-url mono">🔗 {BASE}/project{n}.html</p>', before=True)
