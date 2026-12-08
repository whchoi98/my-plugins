"""pptkit: the pages of an infographic as PowerPoint slides of the same layout, drawn from editable objects.

usage: python pptkit.py <out_dir> [--name NAME] [--sizes 16x9,4x5] [--themes dark,light] <module>[:<slug>] ...
  uv run --no-project --with playwright==1.64.1 --with pillow --with python-pptx python pptkit.py build part0:00-overview
Run it in the work folder, next to infokit.py, buildkit.py and the page modules, with the module list given to
buildkit.py. It writes <out_dir>/<name>_<size>_<theme>.pptx with one slide per page; the canvas keeps its layout at
1 px = 6350 EMU, so 1920 x 1080 px is a 13.333 x 7.5 in slide. NAME defaults to the slug of a single page and to
the name of the work folder otherwise.

No picture of the infographic goes on a slide. The page modules run with a Doc that records every drawing call
(rect, circle, line, path, arrow, text, runs, icon), and each call becomes one PowerPoint object at the same place:
a shape, a line or a freeform, one text box per line of text, one PNG picture per AWS icon (named icon:<set/name>,
the name check_editable.py accepts). SVG that a page adds with Doc.add() has no such object: it is listed and left out.

Exit 0 when every element was carried over, 3 when some were not (the files are still written), 2 on a usage
error or a missing package. python-pptx and lxml are imported only by build(), Playwright only for an SVG icon.
"""
import argparse
import base64
import importlib
import io
import math
import re
import sys
from pathlib import Path

import infokit
from buildkit import DEFAULT_SIZES, SIZES, THEME_NAMES
from infokit import cw, fw, parse_rich, rw, tw

PX = 6350    # EMU per canvas px
PT = 0.5     # pt per canvas px at that scale: a 15 px text is 7.5 pt
# The drawn weight (infokit.fw) to the family name PowerPoint lists for that NanumSquareOTF file
FACES = ((800, "NanumSquareOTF ExtraBold"), (600, "NanumSquareOTF Bold"), (400, "NanumSquareOTF"), (0, "NanumSquareOTF Light"))
CODE_FACE = "D2Coding"
ASCENT = {"body": 0.88, "code": 0.80}   # baseline to the top of the text box, as a share of the font size (fitted to renders)
LINE_H = 1.30                           # height of a text box, as a share of the font size
ICON_PX = 256                           # pixel size of an icon PNG; a larger icon on the canvas gets four times its size
NAMED = {"white": "FFFFFF", "black": "000000"}
NEED = ("python-pptx와 lxml이 필요합니다: "
        "uv run --no-project --with playwright==1.64.1 --with pillow --with python-pptx python pptkit.py ...")


# ----------------------------------------------------------------------------- SVG path data
_TOKEN = re.compile(r"[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?")
_ARGS = dict(M=2, L=2, H=1, V=1, C=6, S=4, Q=4, T=2, A=7)


def _steps(length):
    return max(4, min(24, int(length / 6) + 1))


def _curve(ctrl):
    """Points of a quadratic (3 control points) or cubic (4) Bezier curve, without its start point."""
    out, n = [], _steps(sum(math.dist(a, b) for a, b in zip(ctrl, ctrl[1:])))
    for i in range(1, n + 1):
        t = i / n
        u = 1 - t
        ws = (u * u, 2 * u * t, t * t) if len(ctrl) == 3 else (u ** 3, 3 * u * u * t, 3 * u * t * t, t ** 3)
        out.append((sum(w * p[0] for w, p in zip(ws, ctrl)), sum(w * p[1] for w, p in zip(ws, ctrl))))
    return out


def _arc(p1, rx, ry, rot, large, sweep, p2):
    """Points of an SVG elliptical arc from p1 to p2, without its start point (SVG 1.1, appendix F.6.5)."""
    (x1, y1), (x2, y2) = p1, p2
    rx, ry = abs(rx), abs(ry)
    if not rx or not ry or p1 == p2:
        return [p2]
    c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
    xp, yp = c * dx + s * dy, -s * dx + c * dy
    lam = xp * xp / (rx * rx) + yp * yp / (ry * ry)
    if lam > 1:
        rx, ry = rx * lam ** 0.5, ry * lam ** 0.5
    den = rx * rx * yp * yp + ry * ry * xp * xp
    k = (max(0.0, rx * rx * ry * ry - den) / den) ** 0.5 if den else 0.0
    if large == sweep:
        k = -k
    cxp, cyp = k * rx * yp / ry, -k * ry * xp / rx
    cx, cy = c * cxp - s * cyp + (x1 + x2) / 2, s * cxp + c * cyp + (y1 + y2) / 2

    def angle(ux, uy, vx, vy):
        return math.atan2(ux * vy - uy * vx, ux * vx + uy * vy)

    ux, uy = (xp - cxp) / rx, (yp - cyp) / ry
    t1, dt = angle(1, 0, ux, uy), angle(ux, uy, (-xp - cxp) / rx, (-yp - cyp) / ry)
    if not sweep and dt > 0:
        dt -= 2 * math.pi
    elif sweep and dt < 0:
        dt += 2 * math.pi
    n = _steps(abs(dt) * max(rx, ry))
    pts = [(cx + rx * math.cos(t) * c - ry * math.sin(t) * s, cy + rx * math.cos(t) * s + ry * math.sin(t) * c)
           for t in (t1 + dt * i / n for i in range(1, n + 1))]
    pts[-1] = p2
    return pts


def parse_path(d):
    """SVG path data as contours: [(points, closed)]. Curves and arcs become short straight segments."""
    tokens = _TOKEN.findall(d)
    contours, pts = [], []
    cur = start = (0.0, 0.0)
    cmd, last, ctrl, i = None, "", None, 0

    def end(closed):
        nonlocal pts
        if len(pts) > 1:
            contours.append((pts, closed))
        pts = []

    while i < len(tokens):
        if tokens[i].isalpha():
            cmd, i = tokens[i], i + 1
            if cmd in "Zz":
                end(True)
                cur, last = start, "Z"
                continue
        if cmd is None or cmd in "Zz":
            raise ValueError("path data: a number where a command is expected")
        up, rel = cmd.upper(), cmd.islower()
        a = [float(v) for v in tokens[i:i + _ARGS[up]]]
        if len(a) < _ARGS[up] or any(t.isalpha() for t in tokens[i:i + _ARGS[up]]):
            raise ValueError(f"path data: {cmd} needs {_ARGS[up]} numbers")
        i += _ARGS[up]
        ox, oy = cur if rel else (0.0, 0.0)
        if up == "M":
            end(False)
            cur = start = (a[0] + ox, a[1] + oy)
            pts = [cur]
            cmd = "l" if rel else "L"   # further pairs after a moveto are linetos
            last = "M"
            continue
        if not pts:
            pts = [cur]
        if up == "L":
            new = [(a[0] + ox, a[1] + oy)]
        elif up == "H":
            new = [(a[0] + ox, cur[1])]
        elif up == "V":
            new = [(cur[0], a[0] + oy)]
        elif up in "CS":
            if up == "C":
                c1, c2, to = (a[0] + ox, a[1] + oy), (a[2] + ox, a[3] + oy), (a[4] + ox, a[5] + oy)
            else:
                c1 = (2 * cur[0] - ctrl[0], 2 * cur[1] - ctrl[1]) if last in ("C", "S") else cur
                c2, to = (a[0] + ox, a[1] + oy), (a[2] + ox, a[3] + oy)
            new, ctrl = _curve([cur, c1, c2, to]), c2
        elif up in "QT":
            if up == "Q":
                c1, to = (a[0] + ox, a[1] + oy), (a[2] + ox, a[3] + oy)
            else:
                c1, to = ((2 * cur[0] - ctrl[0], 2 * cur[1] - ctrl[1]) if last in ("Q", "T") else cur), (a[0] + ox, a[1] + oy)
            new, ctrl = _curve([cur, c1, to]), c1
        else:   # A
            new = _arc(cur, a[0], a[1], a[2], bool(a[3]), bool(a[4]), (a[5] + ox, a[6] + oy))
        pts += new
        cur, last = new[-1], up
    end(False)
    return contours


# ----------------------------------------------------------------------------- recording
_BASE = infokit.Doc


def _mul(a, b):
    """Two optional opacities as one; None when neither is given."""
    return None if a is None and b is None else (1.0 if a is None else a) * (1.0 if b is None else b)


class RecDoc(_BASE):
    """infokit.Doc that also keeps its drawing calls in self.ops. The SVG it builds is unchanged."""
    made = []

    def __init__(self, W, H, theme):
        super().__init__(W, H, theme)
        self.ops, self._depth = [], 0
        RecDoc.made.append(self)

    def _draw(self, name, *a, **k):
        """Run the Doc method. What it adds to the SVG is recorded already, so add() is not raw SVG meanwhile."""
        self._depth += 1
        try:
            return getattr(_BASE, name)(self, *a, **k)
        finally:
            self._depth -= 1

    def add(self, s):
        if not self._depth:
            self.ops.append(("raw", dict(why="Doc.add()로 직접 넣은 SVG", svg=s)))
        super().add(s)

    def rect(self, x, y, w, h, rx=0, fill="none", stroke=None, sw=1.0, dash=None, fo=None, so=None, opacity=None):
        self.ops.append(("rect", dict(x=x, y=y, w=w, h=h, rx=rx, fill=self.c(fill), fo=_mul(fo, opacity),
                                      stroke=self.c(stroke), sw=sw, dash=dash, so=_mul(so, opacity))))
        self._draw("rect", x, y, w, h, rx, fill, stroke, sw, dash, fo, so, opacity)

    def circle(self, cx, cy, r, fill="none", stroke=None, sw=1.0, fo=None):
        self.ops.append(("circle", dict(x=cx - r, y=cy - r, w=2 * r, h=2 * r, rx=0, fill=self.c(fill), fo=fo,
                                        stroke=self.c(stroke), sw=sw, dash=None, so=None)))
        self._draw("circle", cx, cy, r, fill, stroke, sw, fo)

    def line(self, x1, y1, x2, y2, stroke="arrow", sw=1.5, dash=None, so=None):
        self.ops.append(("line", dict(pts=[(x1, y1), (x2, y2)], stroke=self.c(stroke), sw=sw, dash=dash, so=so, head=False)))
        self._draw("line", x1, y1, x2, y2, stroke, sw, dash, so)

    def path(self, d, stroke="arrow", sw=1.5, fill="none", dash=None, marker=None, fo=None, so=None):
        # Doc.arrow() draws through path(), so an arrow is recorded here with its head (marker)
        try:
            self.ops.append(("path", dict(contours=parse_path(d), fill=self.c(fill), fo=fo, stroke=self.c(stroke),
                                          sw=sw, dash=dash, so=so, head=bool(marker))))
        except ValueError as exc:
            self.ops.append(("raw", dict(why=str(exc), svg=f'<path d="{d}"/>')))
        self._draw("path", d, stroke, sw, fill, dash, marker, fo, so)

    def text(self, x, y, s, size=16, weight=400, color="text", anchor="start", ls=None, opacity=None, box=None,
             family=None):
        code = bool(family)   # the only other family of an infographic is the code font
        segs = [dict(txt=txt, size=size, weight=sw or weight, color=self.c(sc or color), ls=ls, kind=kind)
                for txt, kind, sw, sc in parse_rich(s)]
        width = (cw("".join(g["txt"] for g in segs), size, fw(weight) >= 600) if code else rw(s, size, weight, ls or 0.0))
        self.ops.append(("text", dict(x=x, y=y, segs=segs, width=width, anchor=anchor, code=code, opacity=opacity)))
        self._draw("text", x, y, s, size, weight, color, anchor, ls, opacity, box, family)

    def runs(self, x, y, runs, anchor="start", box=None):
        # One text box for the line. The gap before a run (dx) is a space run whose character spacing makes up the rest
        segs = []
        for r in runs:
            txt, size, weight, color = r[:4]
            gap = float(r[4]) if len(r) > 4 and r[4] else 0.0
            if gap and segs:
                segs.append(dict(txt=" ", size=size, weight=weight, color=self.c(color), ls=gap - tw(" ", size, weight), kind=None))
            segs.append(dict(txt=txt, size=size, weight=weight, color=self.c(color),
                             ls=float(r[5]) if len(r) > 5 and r[5] else None, kind=None))
        width = sum(tw(g["txt"], g["size"], g["weight"]) + (g["ls"] or 0.0) * len(g["txt"]) for g in segs)
        self.ops.append(("text", dict(x=x, y=y, segs=segs, width=width, anchor=anchor, code=False, opacity=None)))
        self._draw("runs", x, y, runs, anchor, box)

    def icon(self, ref, x, y, size, bold=None):
        bold = infokit.line_bold(ref, size) if bold is None else bold   # the factor the SVG is drawn with
        self.ops.append(("icon", dict(ref=ref, x=x, y=y, size=size, bold=bold)))
        self._draw("icon", ref, x, y, size, bold)


def use_recorder():
    """Make the page modules draw with RecDoc: the ones imported from now on and the ones already loaded."""
    infokit.Doc = RecDoc
    for mod in list(sys.modules.values()):
        if getattr(mod, "Doc", None) is _BASE:
            mod.Doc = RecDoc


def record(fn, theme):
    """Run a page function (landscape or portrait) and return the Doc it drew on."""
    use_recorder()
    RecDoc.made.clear()
    fn(theme)
    if not RecDoc.made:
        raise SystemExit(f"{fn.__module__}.{fn.__name__}(): infokit.Doc으로 그린 장이 없습니다")
    return max(RecDoc.made, key=lambda d: len(d.ops))


# ----------------------------------------------------------------------------- PowerPoint objects
def _need_pptx():
    global etree, Presentation, RGBColor, MSO_CONNECTOR, MSO_SHAPE, MSO_ANCHOR, MSO_AUTO_SIZE, PP_ALIGN, qn, Emu, Pt
    try:
        from lxml import etree
        from pptx import Presentation
        from pptx.dml.color import RGBColor
        from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
        from pptx.enum.text import MSO_ANCHOR, MSO_AUTO_SIZE, PP_ALIGN
        from pptx.oxml.ns import qn
        from pptx.util import Emu, Pt
    except ImportError:
        print(NEED, file=sys.stderr)
        raise SystemExit(2) from None


def _emu(v):
    return Emu(int(round(v * PX)))


def _rgb(color):
    c = NAMED.get(str(color).lower(), str(color).lstrip("#"))
    if len(c) == 3:
        c = "".join(ch * 2 for ch in c)
    if not re.fullmatch(r"[0-9A-Fa-f]{6}", c):
        raise ValueError(f"색 {color!r}은 #RRGGBB가 아님")
    return RGBColor.from_string(c.upper())


def _alpha(parent, value):
    """Opacity of the solid fill under parent (a shape's spPr, a line's ln, a run's rPr)."""
    if value is not None and value < 1:
        clr = parent.find(qn("a:solidFill")).find(qn("a:srgbClr"))
        etree.SubElement(clr, qn("a:alpha")).set("val", str(int(round(max(0.0, value) * 100000))))


def _bare(shape):
    """Take the theme style off (shadow, default fill and line), so only the given values show."""
    style = shape._element.find(qn("p:style"))
    if style is not None:
        shape._element.remove(style)


def _fill(shape, color, opacity):
    if not color or color == "none":
        shape.fill.background()
        return
    shape.fill.solid()
    shape.fill.fore_color.rgb = _rgb(color)
    _alpha(shape._element.spPr, opacity)


def _stroke(shape, o, round_ends=False):
    color, sw = o["stroke"], o["sw"]
    if not color or color == "none":
        shape.line.fill.background()
        return
    shape.line.color.rgb = _rgb(color)
    shape.line.width = Pt(sw * PT)
    ln = shape.line._get_or_add_ln()
    _alpha(ln, o.get("so"))
    if round_ends:
        ln.set("cap", "rnd")
    if o.get("dash"):   # "on off" in px becomes shares of the line width
        on, off = ([float(v) for v in re.split(r"[ ,]+", str(o["dash"]).strip())] * 2)[:2]
        ds = etree.SubElement(etree.SubElement(ln, qn("a:custDash")), qn("a:ds"))
        ds.set("d", str(int(on / sw * 100000)))
        ds.set("sp", str(int(off / sw * 100000)))
    if round_ends:
        etree.SubElement(ln, qn("a:round"))
    if o.get("head"):   # medium: PowerPoint sizes the head of a thin line as if the line were 2 pt
        etree.SubElement(ln, qn("a:tailEnd"), type="triangle", w="med", len="med")


def _connector(sl, p1, p2, o):
    shp = sl.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, _emu(p1[0]), _emu(p1[1]), _emu(p2[0]), _emu(p2[1]))
    _bare(shp)
    _stroke(shp, o, round_ends=True)


def draw_path(sl, o):
    contours = o["contours"]
    filled = bool(o["fill"]) and o["fill"] != "none"
    xs = [x for pts, _ in contours for x, _ in pts]
    ys = [y for pts, _ in contours for _, y in pts]
    flat = not xs or max(xs) - min(xs) < 0.05 or max(ys) - min(ys) < 0.05
    if not filled and (flat or (len(contours) == 1 and len(contours[0][0]) == 2 and not contours[0][1])):
        for pts, _ in contours:   # a straight stroke is a line: its ends can be dragged
            _connector(sl, pts[0], pts[-1], o)
        return len(contours)
    if flat:
        raise ValueError("넓이가 없는 채운 path")
    fb = None
    for pts, closed in contours:   # one freeform shape for the path: its points can be edited
        if fb is None:
            fb = sl.shapes.build_freeform(_emu(pts[0][0]), _emu(pts[0][1]))
        else:
            fb.move_to(_emu(pts[0][0]), _emu(pts[0][1]))
        fb.add_line_segments([(_emu(x), _emu(y)) for x, y in pts[1:]], close=closed)
    shp = fb.convert_to_shape()
    _bare(shp)
    _fill(shp, o["fill"], o["fo"])
    _stroke(shp, o, round_ends=True)
    return 1


def draw_box(sl, kind, o):
    rounded = kind == "rect" and o["rx"]
    shape = MSO_SHAPE.OVAL if kind == "circle" else MSO_SHAPE.ROUNDED_RECTANGLE if rounded else MSO_SHAPE.RECTANGLE
    shp = sl.shapes.add_shape(shape, _emu(o["x"]), _emu(o["y"]), _emu(o["w"]), _emu(o["h"]))
    if rounded:
        shp.adjustments[0] = min(0.5, o["rx"] / min(o["w"], o["h"]))
    _bare(shp)
    _fill(shp, o["fill"], o["fo"])
    _stroke(shp, o)


def draw_text(sl, o):
    code, segs = o["code"], o["segs"]
    size = max(g["size"] for g in segs)   # the largest run sets the baseline of the line
    width = o["width"] + 10
    left = o["x"] - (width if o["anchor"] == "end" else width / 2 if o["anchor"] == "middle" else 0)
    top = o["y"] - ASCENT["code" if code else "body"] * size
    tb = sl.shapes.add_textbox(_emu(left), _emu(top), _emu(width), _emu(size * LINE_H))
    tf = tb.text_frame
    tf.word_wrap, tf.auto_size, tf.vertical_anchor = False, MSO_AUTO_SIZE.NONE, MSO_ANCHOR.TOP
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    p = tf.paragraphs[0]
    p.alignment = {"start": PP_ALIGN.LEFT, "middle": PP_ALIGN.CENTER, "end": PP_ALIGN.RIGHT}[o["anchor"]]
    p.line_spacing = 1.0
    for g in segs:
        r = p.add_run()
        r.text = g["txt"]
        weight = fw(g["weight"])
        face = CODE_FACE if code else next(name for floor, name in FACES if weight >= floor)
        f = r.font
        f.size, f.name = Pt(g["size"] * PT), face
        f.bold = code and weight >= 600   # the body weights are separate families, the code font has a bold face
        f.color.rgb = _rgb(g["color"])
        rpr = r._r.get_or_add_rPr()
        _alpha(rpr, o["opacity"])
        for tag in ("a:ea", "a:cs"):   # Hangul takes the East Asian typeface
            etree.SubElement(rpr, qn(tag)).set("typeface", face)
        if g["kind"]:   # PowerPoint makes a raised or lowered run smaller itself
            rpr.set("baseline", "-25000" if g["kind"] == "sub" else "30000")
        if g["ls"]:
            rpr.set("spc", str(int(round(g["ls"] * PT * 100))))


def render(prs, doc, icons):
    """One slide for one recorded page. Returns (counts by kind, elements that were not carried over)."""
    sl = prs.slides.add_slide(prs.slide_layouts[6])
    counts, left = dict(shape=0, line=0, text=0, icon=0), []
    for n, (kind, o) in enumerate(doc.ops):
        try:
            if kind == "raw":
                left.append((o["why"], o["svg"]))
            elif (kind == "rect" and n == 0 and o["x"] <= 0 and o["y"] <= 0 and o["w"] >= doc.W and o["h"] >= doc.H
                  and o["fill"] != "none" and o["fo"] is None and not o["stroke"]):
                sl.background.fill.solid()   # the rect that paints the canvas is the slide background
                sl.background.fill.fore_color.rgb = _rgb(o["fill"])
            elif kind in ("rect", "circle"):
                draw_box(sl, kind, o)
                counts["shape"] += 1
            elif kind == "line":
                _connector(sl, o["pts"][0], o["pts"][1], o)
                counts["line"] += 1
            elif kind == "path":
                if o["contours"]:
                    counts["line" if o["fill"] in (None, "none") else "shape"] += draw_path(sl, o)
            elif kind == "text":
                if any(g["txt"] for g in o["segs"]):
                    draw_text(sl, o)
                    counts["text"] += 1
            elif kind == "icon":
                pic = sl.shapes.add_picture(io.BytesIO(icons[(o["ref"], o["bold"])]), _emu(o["x"]), _emu(o["y"]),
                                            _emu(o["size"]), _emu(o["size"]))
                pic.name = "icon:" + o["ref"]
                counts["icon"] += 1
        except ValueError as exc:
            left.append((str(exc), kind))
    return counts, left


def icon_pngs(sizes, theme):
    """{(ref, bold): PNG bytes} for sizes = {(ref, bold): largest size on the canvas in px}. bold is the line factor
    of a pictogram or concept icon. SVG icons are drawn with Playwright."""
    out, svgs = {}, []
    for ref in sorted(sizes):
        mime, raw = infokit.icon_source(ref[0], theme, ref[1])
        if mime == "image/png":
            out[ref] = raw
        else:
            svgs.append((ref, raw))
    if svgs:
        try:
            from playwright.sync_api import sync_playwright   # only SVG icons need the browser
        except ImportError:
            print("SVG 아이콘을 PNG로 그리려면 Playwright가 필요합니다: "
                  "uv run --no-project --with playwright==1.64.1 --with pillow --with python-pptx python pptkit.py ...",
                  file=sys.stderr)
            raise SystemExit(2) from None
        with sync_playwright() as p:
            browser = p.chromium.launch()
            page = browser.new_page()
            for ref, raw in svgs:
                px = max(ICON_PX, int(4 * sizes[ref]))
                page.set_viewport_size({"width": px, "height": px})
                uri = "data:image/svg+xml;base64," + base64.b64encode(raw).decode()
                page.set_content("<!doctype html><html><body style='margin:0;background:transparent'>"
                                 f"<img src='{uri}' width='{px}' height='{px}' style='display:block'></body></html>",
                                 wait_until="load")
                page.wait_for_timeout(50)
                out[ref] = page.screenshot(omit_background=True, full_page=False)
            browser.close()
    return out


def build(out_dir, specs, name=None, sizes=DEFAULT_SIZES, themes=THEME_NAMES):
    """Write one .pptx per size and theme. Returns the number of elements that were not carried over."""
    _need_pptx()
    out = Path(out_dir).resolve()
    out.mkdir(parents=True, exist_ok=True)
    name = name or (specs[0][1] if len(specs) == 1 else Path.cwd().name)
    use_recorder()
    mods = [importlib.import_module(mod_name) for mod_name, _ in specs]
    total = 0
    for size in sizes:
        w, h, fn = SIZES[size]
        pages = [(slug, getattr(mod, fn)) for mod, (_, slug) in zip(mods, specs) if hasattr(mod, fn)]
        for theme in themes if pages else ():
            docs = [record(page, theme) for _, page in pages]
            for (slug, _), d in zip(pages, docs):
                if (d.W, d.H) != (w, h):
                    raise SystemExit(f"{slug}: {size} 장의 캔버스는 {w} x {h}이어야 합니다 ({d.W} x {d.H})")
            sizes_px = {}
            for d in docs:
                for kind, o in d.ops:
                    if kind == "icon":
                        key = (o["ref"], o["bold"])
                        sizes_px[key] = max(sizes_px.get(key, 0), o["size"])
            icons = icon_pngs(sizes_px, theme)
            prs = Presentation()
            prs.slide_width, prs.slide_height = _emu(w), _emu(h)
            counts, left = dict(shape=0, line=0, text=0, icon=0), []
            for no, d in enumerate(docs, 1):
                c, miss = render(prs, d, icons)
                counts = {k: counts[k] + c[k] for k in counts}
                left += [(no, why, what) for why, what in miss]
            props = prs.core_properties   # python-pptx's default file carries its author's name
            props.title, props.author, props.last_modified_by = name, "", ""
            props.subject = f"aws-infographic {size} {theme}, same layout, editable objects"
            path = out / f"{name}_{size}_{theme}.pptx"
            prs.save(str(path))
            print(f"== {path.name}: 슬라이드 {len(docs)}장, 도형 {counts['shape']}, 선 {counts['line']}, "
                  f"글 {counts['text']}, 아이콘 {counts['icon']}, 옮기지 못한 요소 {len(left)}")
            for no, why, what in left[:30]:
                print(f"    slide {no}: {why}: {' '.join(str(what).split())[:90]}")
            total += len(left)
    return total


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("out_dir")
    ap.add_argument("modules", nargs="+", metavar="module[:slug]")
    ap.add_argument("--name", help="file name before _<size>_<theme>.pptx")
    ap.add_argument("--sizes", default=",".join(DEFAULT_SIZES), help="16x9, 4x5 or both (default %(default)s)")
    ap.add_argument("--themes", default=",".join(THEME_NAMES), help="dark, light or both (default %(default)s)")
    args = ap.parse_args(argv)
    sizes, themes = tuple(args.sizes.split(",")), tuple(args.themes.split(","))
    bad = [v for v in sizes if v not in SIZES] + [v for v in themes if v not in THEME_NAMES]
    if bad:
        ap.error("모르는 크기나 테마: " + ", ".join(bad))
    specs = [(m.split(":")[0], m.split(":")[1] if ":" in m else m) for m in args.modules]
    return 3 if build(args.out_dir, specs, args.name, sizes, themes) else 0


if __name__ == "__main__":
    sys.path.insert(0, str(Path.cwd()))
    sys.exit(main())
