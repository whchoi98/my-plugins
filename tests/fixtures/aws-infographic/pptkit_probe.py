"""Facts about pptkit.py for tests/structure/test-aws-infographic.sh, one per line.

  pptkit_probe.py paths <work-dir>    the contours parse_path() returns (standard library only)
  pptkit_probe.py record <work-dir>   what the recording Doc keeps for the page template and the fixture page
  pptkit_probe.py pptx <file.pptx>    the parts and the slide XML of a file pptkit.py wrote (standard library only)
"""
import re
import sys
import zipfile


def r(pt):
    return "(%g,%g)" % (round(pt[0], 3), round(pt[1], 3))


def paths(work):
    sys.path.insert(0, work)
    import infokit
    import pptkit
    pp = pptkit.parse_path
    c = pp("M0,0 L10,0 L10,10 Z")
    print("closed: n=%d closed=%s pts=%s" % (len(c), c[0][1], ",".join(r(p) for p in c[0][0])))
    c = pp("M0,0 L10,0 M20,0 L30,0")
    print("two: n=%d closed=%s" % (len(c), ",".join(str(k) for _, k in c)))
    print("relative: " + ",".join(r(p) for p in pp("M10,10 h20 v5 l-5,5")[0][0]))
    print("implicit: " + ",".join(r(p) for p in pp("M0,0 10,0 10,10")[0][0]))
    q = pp("M0,0 Q10,0 10,10")[0][0]
    print("quadratic: first=%s last=%s more=%s inside=%s" % (r(q[0]), r(q[-1]), len(q) > 3,
                                                           all(-0.01 <= x <= 10.01 and -0.01 <= y <= 10.01 for x, y in q)))
    s = pp("M0,0 C10,-10 20,-10 30,0 S50,10 60,0")[0][0]
    print("smooth: last=%s below=%s" % (r(s[-1]), any(y > 5 for x, y in s if x > 30)))
    for name, d in (("arc-sweep", "M0,0 A10,10 0 0 1 20,0"), ("arc-other", "M0,0 A10,10 0 0 0 20,0")):
        a = pp(d)[0][0]
        print("%s: last=%s top=%s bottom=%s" % (name, r(a[-1]), any(y < -9.9 and 9 < x < 11 for x, y in a),
                                                any(y > 9.9 and 9 < x < 11 for x, y in a)))
    a = pp("M0,0 A10,10 0 0 1 10,10")[0][0]   # a quarter: the center is (0,10), not (10,0)
    print("arc-quarter: mid=%s inside=%s" % (any(abs(x - 7.07) < 0.4 and abs(y - 2.93) < 0.4 for x, y in a),
                                             all(-0.01 <= x <= 10.01 and -0.01 <= y <= 10.01 for x, y in a)))
    a = pp("M0,0 A10,10 0 1 1 10,10")[0][0]   # the long way round the other center
    print("arc-large: far=%s last=%s" % (any(x > 19 for x, _ in a) and any(y < -9 for _, y in a), r(a[-1])))
    try:
        pp("M0,0 L5")
        print("bad: accepted")
    except ValueError:
        print("bad: ValueError")
    c = pp(infokit.poly_d([(0, 0), (100, 0), (100, 50)], 10))
    print("poly_d: n=%d first=%s last=%s corner=%s" % (len(c), r(c[0][0][0]), r(c[0][0][-1]),
                                                     all((x, y) != (100, 0) for x, y in c[0][0])))


def record(work):
    sys.path.insert(0, work)
    import page_template                      # loaded before the recorder is put in
    plain = page_template.landscape("dark")
    import pptkit
    import pptkit_page
    import pptkit_raw
    doc = pptkit.record(page_template.landscape, "dark")
    body = "\n".join(doc.out)
    kinds = [k for k, _ in doc.ops]
    print("template: same-svg=%s raw=%d" % (doc.svg() == plain, kinds.count("raw")))
    print("template: " + " ".join("%s=%d/%d" % (k, kinds.count(k), body.count(tag)) for k, tag in
                                  (("rect", "<rect "), ("circle", "<circle "), ("path", "<path "), ("text", "<text "), ("icon", "<image "))))
    doc = pptkit.record(pptkit_page.landscape, "light")
    ops = doc.ops
    print("fixture: " + " ".join("%s=%d" % (k, [a for a, _ in ops].count(k)) for k in ("rect", "circle", "line", "path", "text", "icon", "raw")))
    paths_ = [o for k, o in ops if k == "path"]
    print("fixture paths: heads=%s contours=%s dashes=%s" % ("".join("1" if o["head"] else "0" for o in paths_),
                                                           ",".join(str(len(o["contours"])) for o in paths_),
                                                           sum(1 for o in paths_ if o["dash"])))
    box = [o for k, o in ops if k == "rect"][3]
    print("fixture opacity: fo=%.2f so=%.2f color=%s" % (box["fo"], box["so"], box["fill"]))
    texts = [o for k, o in ops if k == "text"]
    rich = next(o for o in texts if any(g["kind"] for g in o["segs"]))
    print("fixture rich: " + "|".join("%s:%s:%s:%s" % (g["txt"], g["kind"], g["weight"], g["color"]) for g in rich["segs"]))
    code = next(o for o in texts if o["code"])
    print("fixture code: %s code=%s" % (code["segs"][0]["txt"], code["code"]))
    gap = next(o for o in texts if len(o["segs"]) == 3 and o["segs"][1]["txt"] == " ")
    print("fixture runs: %s gap=%s" % ("|".join(g["txt"] for g in gap["segs"]), gap["segs"][1]["ls"] > 0))
    doc = pptkit.record(pptkit_raw.landscape, "light")
    raw = [o for k, o in doc.ops if k == "raw"]
    print("raw: n=%d %s" % (len(raw), " / ".join(o["svg"][:12] for o in raw)))


def pptx(path):
    z = zipfile.ZipFile(path)
    names = z.namelist()
    slides = sorted(n for n in names if re.fullmatch(r"ppt/slides/slide\d+\.xml", n))
    pres = z.read("ppt/presentation.xml").decode()
    size = re.search(r'<p:sldSz cx="(\d+)" cy="(\d+)"', pres)
    core = z.read("docProps/core.xml").decode()
    print("slides=%d size=%sx%s svg=%d" % (len(slides), size.group(1), size.group(2), sum(n.lower().endswith(".svg") for n in names)))
    print("props: title=%s modified=[%s] creator=[%s]" % (
        re.search(r"<dc:title>([^<]*)", core).group(1),
        (re.search(r"<cp:lastModifiedBy>([^<]*)", core) or [None, ""])[1], (re.search(r"<dc:creator>([^<]*)", core) or [None, ""])[1]))
    x = z.read(slides[0]).decode()
    bg = re.search(r'<p:bg>.*?<a:srgbClr val="([0-9A-F]{6})"', x, flags=re.S)
    print("bg=%s" % (bg.group(1) if bg else "none"))
    print("pics=%d names=%s" % (x.count("<p:pic>"), ",".join(re.findall(r'<p:cNvPr id="\d+" name="(icon:[^"]*)"', x))))
    print("style=%d custDash=%d triangle=%d alpha=%d custGeom=%d cxnSp=%d round=%d" % (
        x.count("<p:style>"), x.count("<a:custDash>"), x.count('<a:tailEnd type="triangle" w="med" len="med"/>'),
        x.count("<a:alpha "), x.count("<a:custGeom>"), x.count("<p:cxnSp>"), x.count("<a:round/>")))
    print("caps=%d adj=%s" % (x.count('cap="rnd"'), ",".join(sorted(set(re.findall(r'<a:gd name="adj" fmla="val (\d+)"/>', x)), key=int))))
    boxes = re.findall(r"<p:txBody>.*?</p:txBody>", x, flags=re.S)
    texts = [b for b in boxes if "<a:t>" in b]
    print("textboxes=%d nowrap=%d" % (len(texts), sum('wrap="none"' in b for b in texts)))
    print("faces=" + ",".join(sorted(set(re.findall(r'<a:latin typeface="([^"]+)"', x)))))
    for b in texts:
        runs = re.findall(r"<a:r>(.*?)</a:r>", b, flags=re.S)
        line = "".join(re.search(r"<a:t>(.*?)</a:t>", r_, flags=re.S).group(1) for r_ in runs)
        if line.startswith("nodeSelector"):
            print("code: bold=%s face=%s ea=%s" % ('b="1"' in runs[0], re.search(r'<a:latin typeface="([^"]+)"', runs[0]).group(1),
                                                 re.search(r'<a:ea typeface="([^"]+)"', runs[0]).group(1)))
        if line.startswith("x2"):
            print("rich: sup=%d sub=%d sizes=%s colors=%s" % (b.count('baseline="30000"'), b.count('baseline="-25000"'),
                                                              ",".join(sorted(set(re.findall(r'sz="(\d+)"', b)))),
                                                              ",".join(sorted(set(re.findall(r'<a:srgbClr val="([0-9A-F]{6})"', b))))))
        if line.startswith("제목"):
            print("runs: n=%d spc=%s" % (len(runs), ",".join(re.findall(r'spc="(-?\d+)"', b))))
        if line == "가운데":
            print("middle: algn=%s alpha=%s color=%s" % (re.search(r'algn="(\w+)"', b).group(1), re.search(r'<a:alpha val="(\d+)"', b).group(1),
                                                         re.search(r'<a:srgbClr val="([0-9A-F]{6})"', b).group(1)))


if __name__ == "__main__":
    {"paths": paths, "record": record, "pptx": pptx}[sys.argv[1]](sys.argv[2])
