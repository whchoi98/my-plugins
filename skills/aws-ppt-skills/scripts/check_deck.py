#!/usr/bin/env python3
"""Lint a finished deck against the skill rules (run after apply_template.py, before visual QA).

Checks
  ERROR  slide size differs from the 13.333 x 7.5 in template, or template not applied (AWS_* layout)
  ERROR  footer text drawn on a slide (copyright belongs to the template)
  ERROR  middle dot (U+00B7) or em-dash (U+2014) in slide text or notes
  ERROR  native chart without an embedded Excel workbook (chart would not be editable)
  ERROR  a diagram, a graph or a figure placed as a picture: an SVG inside a picture, a picture that is neither
         an AWS icon ("icon:<set/name>", addIcon()) nor a user-supplied screenshot or photo ("photo:<file>",
         addPhoto()), or an icon picture wider or taller than 1.2 in. Diagrams are drawn from shapes, lines
         and icon pictures (references/diagrams.md), graphs with addNativeChart()
  ERROR  an accent bar on an edge of a box: a thin colored bar along the left, right or top edge of a card, a row
         or a callout (side accent bar, side-tab card), or a thin colored bar beside one text box. A shape
         named "data:<label>" is a data bar (addBudgetBars()) and is left alone
  ERROR  a pill badge: a label in a rounded box whose corner radius is 40% or more of its shorter side
  WARN   presentation time on the Agenda or in speaker notes (10분, 30분 동안, 시간 관계상),
         slide text ending in a predicate (~합니다, ~입니다 ...) instead of a noun phrase,
         fonts other than NanumSquareOTF Bold / D2Coding, top-anchored text outside code boxes,
         speaker notes shorter than 4 lines, each "photo:" picture (named so that the report can say
         which screenshots or photos the deck holds),
         a bulleted list (lists are numbered by PowerPoint),
         a list marker typed into the text ("1. ", "- " or a circled number in front of two or more
         paragraphs of one text box),
         a numbered item that wraps to a second line (the width of the line is taken from the advance
         widths of NanumSquareOTF Bold; one item, one line),
         a numbered item that wraps in the QA picture: it fits by those widths and is too wide only with
         the space LibreOffice adds where Hangul meets a Latin letter, a digit or a mark

Usage
  python3 check_deck.py <Deck>.pptx
"""
from __future__ import annotations

import re
import sys
from pptx import Presentation
from pptx.util import Emu

A = "{http://schemas.openxmlformats.org/drawingml/2006/main}"
C = "{http://schemas.openxmlformats.org/drawingml/2006/chart}"
P = "{http://schemas.openxmlformats.org/presentationml/2006/main}"
ALLOWED_FONTS = {"NanumSquareOTF Bold", "D2Coding"}
ICON_MAX_IN = 1.2   # same limit as ../../aws-infographic/scripts/check_editable.py
REDRAW = "draw a diagram from shapes, lines and addIcon() pictures (references/diagrams.md), a graph with addNativeChart()"
BAD_CHARS = {"·": "middle dot", "—": "em-dash"}
# Slide copy must end in a noun phrase ("컨테이너 이미지로 배포"), not a predicate ("배포합니다.").
PREDICATE_END = re.compile(r"(습니다|합니다|입니다|됩니다|있습니다|없습니다|십시오|하세요|해요|이다|한다|된다)[.!?]?\s*$")
# No presentation time on the Agenda or in scripts. "1분기", "3분의 1" etc. are content, not time.
MINUTES = r"\d+\s*분(?![기의할산석류야포리배])|\d+\s*(?:min|mins|minutes)\b"
TIME_TALK = re.compile(MINUTES + r"|시간\s*배분|시간\s*관계상|남은\s*시간", re.I)
AGENDA_TIME = re.compile(MINUTES, re.I)
# Design tells (SKILL.md "Accent bars on an edge", "Pill badges"). Lengths are inches on the 10 in wide slide the
# helpers draw on; main() scales them to the width of the deck.
BAR_MIN, BAR_MAX = 0.02, 0.14      # thickness of a bar; a hairline is thinner, a header band thicker
LINE_BAR_MIN = 0.03                # a line this thick (about 2.2 pt) and solid, without an arrowhead, is a bar
BAR_LEN = 0.25                     # shortest bar
BOX_MIN_W, BOX_MIN_H = 0.60, 0.25  # smallest box that can carry a bar
EDGE_TOL = 0.03                    # how far a bar may sit from the edge it follows
TEXT_GAP = 0.25                    # a bar this close to the left of one text box belongs to it
PILL_ADJ = 40000                   # corner radius / shorter side, in 1/100000 (50000 is a full capsule)
PILL_MAX_H = 0.50                  # a badge is small; a tall rounded panel is not one
COLORED = 48                       # max - min of the RGB channels; grays and white are hairlines, not accents
# Lists (SKILL.md "Lists", "One item, one line"). A number, a dash or a symbol typed in front of a paragraph:
LIST_MARK = re.compile(r"^\s*(?:\(?\d{1,2}[.)]\s|[①-⑳]|[-*•∙▪■●○◦‣–]\s)")
DEFAULT_INSET = 91440              # left and right inset of a text box that names none (0.1 in)


def _box(el):
    """(x, y, w, h) of a shape in EMU, or None when it has no size or is rotated."""
    xfrm = el.find(f"{P}spPr/{A}xfrm")
    if xfrm is None or xfrm.get("rot", "0") not in ("0", ""):
        return None
    off, ext = xfrm.find(f"{A}off"), xfrm.find(f"{A}ext")
    if off is None or ext is None:
        return None
    return int(off.get("x", "0")), int(off.get("y", "0")), int(ext.get("cx", "0")), int(ext.get("cy", "0"))


def _plain_line(ln):
    """True for a solid line without an arrowhead: an arrow or a dashed line of a diagram is not a bar."""
    for end in ("headEnd", "tailEnd"):
        e = ln.find(f"{A}{end}")
        if e is not None and e.get("type", "none") != "none":
            return False
    dash = ln.find(f"{A}prstDash")
    return dash is None or dash.get("val", "solid") == "solid"


def _colored(fill):
    """True for a solid fill that is not a gray, white or black (a theme color counts as colored)."""
    if fill is None:
        return False
    rgb = fill.find(f"{A}srgbClr")
    if rgb is None:
        return True
    v = rgb.get("val", "000000")
    ch = [int(v[i:i + 2], 16) for i in (0, 2, 4)]
    return max(ch) - min(ch) >= COLORED


def design_tells(sp_tree, scale):
    """Accent bars on an edge of a box or beside a text box, and pill badges. Returns error texts."""
    emu = 914400 * scale   # EMU per inch of the 10 in wide design slide
    bars, boxes, labels, pills, found = [], [], [], [], []
    for el in sp_tree.iter(f"{P}sp", f"{P}cxnSp"):
        if el.find(f"{P}nvSpPr/{P}nvPr/{P}ph") is not None:
            continue
        box = _box(el)
        if box is None:
            continue
        x, y, w, h = (v / emu for v in box)
        sp_pr = el.find(f"{P}spPr")
        geom = sp_pr.find(f"{A}prstGeom")
        prst = geom.get("prst", "") if geom is not None else ""
        fill, ln = sp_pr.find(f"{A}solidFill"), sp_pr.find(f"{A}ln")
        stroke = ln.find(f"{A}solidFill") if ln is not None else None
        nv = el.find(f"{P}nvSpPr/{P}cNvPr")
        if nv is None:
            nv = el.find(f"{P}nvCxnSpPr/{P}cNvPr")
        name = nv.get("name", "") if nv is not None else ""
        text = "".join(t.text or "" for t in el.iter(f"{A}t")).strip()
        if text:
            labels.append((x, y, w, h, text))
        if name.startswith("data:"):
            continue
        if el.tag == f"{P}cxnSp" or prst == "line":   # a thick colored line is a bar as well (pptxgenjs writes p:sp)
            thick = int(ln.get("w", "0")) / 12700 / 72 if ln is not None else 0.0
            if _colored(stroke) and _plain_line(ln) and thick >= LINE_BAR_MIN and min(w, h) < 0.005 and max(w, h) >= BAR_LEN:
                bars.append((x - thick / 2, y, thick, h) if w < h else (x, y - thick / 2, w, thick))
            continue
        thin, long_ = min(w, h), max(w, h)
        if prst in ("rect", "roundRect") and not text and _colored(fill) \
                and BAR_MIN <= thin <= BAR_MAX and long_ >= BAR_LEN and long_ >= 3 * thin:
            bars.append((x, y, w, h))
            continue
        if "ect" in prst and (fill is not None or stroke is not None) and w >= BOX_MIN_W and h >= BOX_MIN_H:
            boxes.append((x, y, w, h))
        if prst == "roundRect" and (fill is not None or stroke is not None) and h <= PILL_MAX_H and w >= 1.4 * h:
            gd = geom.find(f"{A}avLst/{A}gd[@name='adj']")
            adj = int(gd.get("fmla", "val 16667").split()[-1]) if gd is not None else 16667
            if adj >= PILL_ADJ:
                pills.append((x, y, w, h, adj, text))

    for bx, by, bw, bh in bars:
        side = None
        for x, y, w, h in boxes:
            if bw < bh:   # a vertical bar: the left or the right edge
                inside = by >= y - EDGE_TOL and by + bh <= y + h + EDGE_TOL and bh >= 0.6 * h
                if inside and (abs(bx - x) <= EDGE_TOL or abs(bx + bw - x) <= EDGE_TOL):
                    side = "left"
                elif inside and (abs(bx + bw - (x + w)) <= EDGE_TOL or abs(bx - (x + w)) <= EDGE_TOL):
                    side = "right"
            else:         # a horizontal bar: the top edge
                inside = bx >= x - EDGE_TOL and bx + bw <= x + w + EDGE_TOL and bw >= 0.6 * w
                if inside and (abs(by - y) <= EDGE_TOL or abs(by + bh - y) <= EDGE_TOL):
                    side = "top"
            if side:
                break
        if side:
            found.append(f"accent bar on the {side} edge of a box at ({bx:.2f}, {by:.2f}) in - a card, a row or a "
                         "callout is set apart by its fill and a hairline border only (side accent bar, side-tab card)")
            continue
        if bw < bh:   # no box: a bar that stands beside one text box, such as a title
            for x, y, w, h, text in labels:
                overlap = min(by + bh, y + h) - max(by, y)
                if 0 <= x - (bx + bw) <= TEXT_GAP and overlap >= 0.6 * bh and bh <= 1.5 * h:
                    found.append(f"accent bar beside the text '{text[:16]}' at ({bx:.2f}, {by:.2f}) in - "
                                 "a title or a text block carries no colored bar at its side")
                    break
    for x, y, w, h, adj, text in pills:
        if not text:   # the label may sit in a text box drawn over the shape: centered on it, or starting inside it
            text = next((t for lx, ly, lw, lh, t in labels
                         if y <= ly + lh / 2 <= y + h and (x <= lx + lw / 2 <= x + w or x <= lx <= x + w / 2)), "")
        if text:
            found.append(f"pill badge '{text[:16]}' ({w:.2f} x {h:.2f} in, corner radius {adj // 1000}% of the "
                         "shorter side) - write the label as plain text, or use a rectRadius of 0.04 to 0.06 in")
    return found


# Advance widths of U+0020 to U+007E in 1/1000 em: ASCII_W of the helper block of SKILL.md, number for number.
ASCII_W = (250, 300, 387, 614, 628, 893, 677, 228, 337, 337, 469, 600, 294, 420, 294, 437, 610, 610, 610, 610, 610, 610,
           610, 610, 610, 610, 354, 354, 610, 610, 610, 542, 993, 673, 635, 644, 688, 598, 568, 671, 697, 263, 472, 655,
           546, 850, 701, 706, 617, 698, 645, 616, 571, 684, 673, 975, 655, 625, 613, 389, 959, 389, 524, 500, 610, 552,
           596, 509, 596, 562, 386, 596, 599, 259, 276, 561, 253, 899, 599, 588, 596, 596, 417, 498, 389, 595, 522, 765,
           525, 526, 493, 449, 294, 449, 600)


def _line_em(text, spaced=True):
    """Width of one line in em: the numbers of lineW() in the helper block of SKILL.md. Hangul and every other glyph
    outside ASCII 0.91 em (NanumSquareOTF Bold), an ASCII character its own advance, and 0.25 em where Hangul meets
    a Latin letter, a digit or a mark (the space LibreOffice adds there). spaced=False leaves that space out: the
    width by the advance widths of the font alone."""
    width, prev = 0, 0      # prev: 1 after Hangul or another East Asian glyph, 2 after a Latin letter, a digit or a mark
    for ch in text:
        cp = ord(ch)
        kind = 1 if cp > 0x2E7F else 2 if 0x20 < cp < 0x250 else 0
        width += ASCII_W[cp - 0x20] if 0x20 <= cp <= 0x7E else 910
        if spaced and kind and prev and kind != prev:
            width += 250
        if kind:
            prev = kind
    return width / 1000


def list_tells(sp_tree):
    """Bulleted lists, list markers typed into the text and numbered items that wrap. Returns warning texts."""
    found = []
    for sp in sp_tree.iter(f"{P}sp"):
        body = sp.find(f"{P}txBody")
        if body is None or sp.find(f"{P}nvSpPr/{P}nvPr/{P}ph") is not None:
            continue
        if "D2Coding" in {el.get("typeface") for el in sp.iter(f"{A}latin")}:
            continue   # code keeps its own lines, prompts and dashes
        box, body_pr = _box(sp), body.find(f"{A}bodyPr")
        inner = None   # width the text can use, in EMU; None when the box does not wrap its text
        if box is not None and body_pr is not None and body_pr.get("wrap", "square") != "none":
            inner = box[2] - int(body_pr.get("lIns", DEFAULT_INSET)) - int(body_pr.get("rIns", DEFAULT_INSET))
        bullets, typed = [], []
        for para in body.iter(f"{A}p"):
            line = "".join(t.text or "" for t in para.iter(f"{A}t")).strip()
            if not line:
                continue
            ppr = para.find(f"{A}pPr")
            if ppr is not None and ppr.find(f"{A}buChar") is not None:
                bullets.append(line)
            elif ppr is not None and ppr.find(f"{A}buAutoNum") is not None:
                sizes = [int(r.get("sz")) for r in para.iter(f"{A}rPr") if r.get("sz")]
                if inner is None or not sizes:
                    continue
                room, em = inner - int(ppr.get("marL", "0")), max(sizes) / 100 * 12700     # EMU; one em of the largest run
                if _line_em(line, False) * em > room:
                    found.append(f"list item wraps to a second line ('{line[:16].rstrip()}') - one item, one line: "
                                 "shorten it, or let fitList() place the list")
                elif _line_em(line) * em > room:
                    found.append(f"list item wraps in the QA picture ('{line[:16].rstrip()}') - it fits by the advance widths "
                                 "of the font; LibreOffice adds space where Hangul meets a Latin letter, a digit or a mark: "
                                 "check the slide in PowerPoint before shortening it")
            elif LIST_MARK.match(line):
                typed.append(line)
        if bullets:
            found.append(f"bulleted list ('{bullets[0][:16].rstrip()}') - a list is numbered by PowerPoint: "
                         "numbered(), add2Col(), addCardGrid()")
        if len(typed) >= 2:
            found.append(f"list marker typed into the text ('{typed[0][:16].rstrip()}') - let PowerPoint number the list: numbered()")
    return found


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    prs = Presentation(sys.argv[1])
    errors, warns = [], []
    w, h = Emu(prs.slide_width).inches, Emu(prs.slide_height).inches
    if abs(w - 13.333) > 0.01 or abs(h - 7.5) > 0.01:
        errors.append(f"slide size {w:.3f}x{h:.3f} in, expected 13.333x7.5 (template)")

    for i, slide in enumerate(prs.slides, 1):
        tag = f"slide {i}"
        if slide.slide_layout.name.upper().startswith("AWS_"):
            errors.append(f"{tag}: template not applied (layout {slide.slide_layout.name}) - run apply_template.py")
        sp_tree = slide.shapes._spTree
        texts = []
        for t in sp_tree.iter(f"{A}t"):
            texts.append(t.text or "")
        joined = "".join(texts)
        if "agenda" in slide.slide_layout.name.lower() and AGENDA_TIME.search(joined):
            warns.append(f"{tag}: time on the Agenda ('{AGENDA_TIME.search(joined).group(0)}') - rows carry number, title, meta only")
        if "Amazon Web Services, Inc." in joined or "© 20" in joined:
            errors.append(f"{tag}: copyright/footer text drawn on the slide - the template provides it")
        for ch, name in BAD_CHARS.items():
            if ch in joined:
                errors.append(f"{tag}: {name} in slide text")
        fonts = set()
        for shape in sp_tree.iterchildren():
            if shape.find(f"{P}nvSpPr/{P}nvPr/{P}ph") is not None:
                continue  # template-owned placeholder (slide number) keeps the template's own font
            for tag_name in ("latin", "ea"):
                for el in shape.iter(f"{A}{tag_name}"):
                    face = el.get("typeface", "")
                    if face and not face.startswith("+"):
                        fonts.add(face)
        odd = sorted(fonts - ALLOWED_FONTS)
        if odd:
            warns.append(f"{tag}: fonts outside the standard set: {', '.join(odd)}")
        for sp in sp_tree.iter(f"{P}sp"):
            if sp.find(f"{P}nvSpPr/{P}nvPr/{P}ph") is not None:
                continue
            faces = {el.get("typeface") for el in sp.iter(f"{A}latin")}
            if "D2Coding" not in faces:
                for para in sp.iter(f"{A}p"):
                    line = "".join(t.text or "" for t in para.iter(f"{A}t")).strip()
                    if line and PREDICATE_END.search(line):
                        warns.append(f"{tag}: predicate ending, use a noun phrase: '{line[-24:]}'")
        for sp in sp_tree.iter(f"{P}sp"):
            body = sp.find(f"{P}txBody/{A}bodyPr")
            if body is None or body.get("anchor") != "t":
                continue
            faces = {el.get("typeface") for el in sp.iter(f"{A}latin")}
            if "D2Coding" not in faces and "".join(x.text or "" for x in sp.iter(f"{A}t")).strip():
                warns.append(f"{tag}: top-anchored text box (use valign middle; code boxes excepted)")
        for pic in sp_tree.iter(f"{P}pic"):
            name = pic.find(f"{P}nvPicPr/{P}cNvPr").get("name", "")
            ext = pic.find(f"{P}spPr/{A}xfrm/{A}ext")
            pw, ph = (int(ext.get("cx", "0")) / 914400, int(ext.get("cy", "0")) / 914400) if ext is not None else (0.0, 0.0)
            size = f"{pw:.2f} x {ph:.2f} in"
            if any(e.tag.endswith("}svgBlip") for e in pic.iter()):
                errors.append(f"{tag}: picture '{name}' holds an SVG - {REDRAW}")
            elif name.startswith("icon:"):
                if max(pw, ph) > ICON_MAX_IN:   # a figure pasted under the icon name
                    errors.append(f"{tag}: icon picture '{name}' is {size}, over the {ICON_MAX_IN} in limit - {REDRAW}")
            elif name.startswith("photo:"):
                warns.append(f"{tag}: picture '{name}' ({size}) - only a screenshot or photo the user supplied; name it in the report")
            else:
                errors.append(f"{tag}: picture '{name}' ({size}) is neither an AWS icon (addIcon) nor a user-supplied photo (addPhoto) - {REDRAW}")
        errors.extend(f"{tag}: {msg}" for msg in design_tells(sp_tree, w / 10.0))
        warns.extend(f"{tag}: {msg}" for msg in list_tells(sp_tree))
        for gf in slide.shapes:
            if getattr(gf, "has_chart", False) and gf.has_chart:
                part = gf.chart.part
                if part.chart_workbook.xlsx_part is None:
                    errors.append(f"{tag}: chart '{gf.name}' has no embedded workbook (not editable)")
        notes = slide.notes_slide.notes_text_frame.text if slide.has_notes_slide else ""
        lines = [ln for ln in notes.splitlines() if ln.strip()]
        for ch, name in BAD_CHARS.items():
            if ch in notes:
                errors.append(f"{tag}: {name} in speaker notes")
        hit = TIME_TALK.search(notes)
        if hit:
            warns.append(f"{tag}: presentation time in speaker notes ('{hit.group(0)}')")
        if len(lines) < 4:
            warns.append(f"{tag}: speaker notes have {len(lines)} line(s), expected 4+ (one sentence per line)")

    for msg in errors:
        print("ERROR", msg)
    for msg in warns:
        print("WARN ", msg)
    print(f"{len(prs.slides)} slides, {len(errors)} error(s), {len(warns)} warning(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
