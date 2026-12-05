"""Fixture page for pptkit.py: every drawing call of infokit.Doc once. The icon is a PNG of the bundle, so no browser."""
from infokit import Doc, CODE_FAMILY, check, cross, section, tag

RAW = False   # pptkit_raw.py turns this on: SVG added with Doc.add() and path data that cannot be read


def landscape(theme):
    d = Doc(1920, 1080, theme)
    d.rect(0, 0, 1920, 1080, fill="bg")
    section(d, 48, 140, 900, 400, 1, "경로", "한 줄 요지")
    d.rect(100, 300, 200, 80, rx=12, fill="blueF", fo=0.14, stroke="blue", sw=1.2, dash="8 6")
    d.rect(340, 300, 120, 80, fill="card", fo=0.8, stroke="line2", so=0.5, opacity=0.5)
    d.circle(540, 340, 30, fill="orangeF", fo=0.2, stroke="orange", sw=1.5)
    d.line(100, 420, 400, 420, stroke="line2", sw=1.0, dash="4 4")
    d.arrow([(100, 460), (300, 460)], color="orange")
    d.arrow([(100, 500), (200, 500), (200, 560), (320, 560)], color="blue", dash="6 5")
    d.arrow([(360, 500), (360, 560)], head=False)
    d.path("M600,300 C640,260 680,340 720,300 S800,260 840,300", stroke="purple", sw=2)
    d.path("M600,400 L700,400 L650,470 Z", stroke="pink", fill="pinkF", fo=0.3)
    d.path("M760,400 A40,40 0 0 1 840,400", stroke="green", sw=2)
    check(d, 600, 500, 14)
    cross(d, 640, 500, 14)
    d.text(100, 640, "x^{2} H_{2}O **굵게** [orange]{주황}", 18, 400, "text")
    d.text(500, 640, "가운데", 16, 700, "muted", "middle", ls=1.2, opacity=0.6)
    d.text(900, 640, "오른쪽", 16, 400, "text2", "end")
    d.text(100, 700, "nodeSelector: spot", 14, 400, "text", family=CODE_FAMILY)
    d.runs(100, 760, [("제목", 21, 700, "text", 0, 0.2), ("요지", 15, 400, "muted", 14)])
    tag(d, 100, 800, "태그", "green")
    d.icon("agentcore-light/Agentcore", 300, 790, 40)
    if RAW:
        d.add('<polygon points="10,10 40,10 25,40" fill="#FF9900"/>')
        d.path("M10,10 L20")
    return d.svg()
