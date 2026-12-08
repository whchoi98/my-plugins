# Charts and Diagrams in aws-ppt-skills Decks

Read this when a slide needs a graph, an AWS architecture, or a structure diagram.

## 1. The rule: a diagram is drawn, never pasted

A diagram on a slide is made of PowerPoint objects: shapes with their text inside, lines, text boxes, and one picture per AWS icon. The person who gets the deck can select a box, a label, an arrow or an icon, then move, restyle, retype or delete it.

- No diagram goes on a slide as a picture: no PNG, no SVG, no screenshot of a figure, no export from `/my-plugins:aws-diagram` or `/my-plugins:aws-diagram-design`, whole or cropped.
- No text is baked into a picture. A label is the text of its shape or a text box.
- The only pictures in a deck are AWS icons placed with `addIcon()` (one PNG per icon, named `icon:<set/name>`) and a screenshot or photo the user supplied, placed with `addPhoto()`. `check_deck.py` reports every other picture as an error.
- An AWS service is shown with its official icon. Never draw an icon from shapes.
- A subject that is not an AWS service (a person, a device, data, security, cost, an industry) takes a pictogram or a concept icon from the same bundle, placed with `addIcon()` like any icon (§4). Never show a service with a pictogram.

## 2. Routing

Decide in this order:

1. **Numbers across categories or time** (comparison, trend, share, correlation, schedule) → native chart with `addNativeChart()` (§3).
2. **AWS architecture or cloud infrastructure** (services, VPC and subnets, the path between AWS services) → `addGroup()`, `addService()`, `addArrow()` with official icons (§4 to §6).
3. **Any other structure in the slide content** (process, decision, sequence, timeline, ownership, hierarchy, overlap, positioning) → `addNode()`, `addArrow()` and plain shapes (§7).
4. **Two to four elements in a simple compare or stack** → the helpers of the main block (`addSplitCompare`, `addBudgetBars`, 4-layer and step-flow patterns).

The two diagram skills are sources of knowledge here, not of pictures:

- Icon names come from `/my-plugins:aws-diagram`: `python3 "$SKILL_DIR/../aws-diagram/scripts/find_icon.py" <keyword>` prints `set/name`. Its `references/diagram_guide.md` holds the group conventions that §6 follows.
- The form of a structure diagram comes from `/my-plugins:aws-diagram-design`: §3 of `$SKILL_DIR/../aws-diagram-design/SKILL.md` picks the semantic pattern and the visual type, and `references/type-<type>.md` there gives the layout rules of that type. Read them, then draw with the helpers below. Do not run its export.

If that selection points to a chart type (bar, line, scatter, Gantt, radar), keep its type choice and emphasis and build the chart natively from the same data.

## 3. Native charts - `addNativeChart(s, kind, data, opts)`

pptxgenjs writes a real PowerPoint chart plus an embedded Excel workbook, so the user can right-click > Edit Data and change values, series or labels later.

| kind | Use for | Notes |
|---|---|---|
| `col` / `bar` | category comparison (vertical / horizontal) | single series: one neutral color, `highlight` category in the accent |
| `stackedCol` / `stackedBar` / `percentCol` | composition, part of a whole across categories | first series is the accent by default |
| `line` / `area` | trend over time | first series accent, others gray |
| `doughnut` / `pie` | share of one total, 5 slices or fewer | labels in percent (`0%`), legend at the bottom |
| `scatter` | correlation of two variables | `data[0].values` = X values, next series = Y values |
| `radar` | 3 to 5 criteria across a few entities | keep to 2-3 series |

- `data` uses the pptxgenjs shape: `[{ name, labels: [...], values: [...] }]`.
- `opts`: `{ x, y, w, h, highlight, showValues, showLegend, valueFormat, valMin, valMax, title, colors, raw }` in design units. `highlight` is the accent index: a category for single-series col/bar/pie/doughnut (default: the largest value), a series otherwise (default: 0). `raw` passes any other pptxgenjs chart option.
- 50명 미만 (`AUDIENCE = "small"`): accent on the highlight only, everything else `C.chartNeutral` / `C.chartGrays`. 100명 이상 (`"large"`): the theme's multi-color accents.
- Default box is the body zone `(0.42, 1.50, 9.16 x 2.95)`. Two charts side by side: `w 5.30` + `w 3.68` with a 0.18 gap.
- Axis, legend and data labels use `NanumSquareOTF Bold` at 10pt design (13pt output) in `C.slate`; gridlines `C.chartGrid`; plot and chart areas stay transparent so the template background shows.
- **Gantt**: `stackedBar` with an offset series and a duration series, the offset painted as the background:

```javascript
addNativeChart(s, "stackedBar", [
  { name: "시작", labels: ["설계", "구축", "검증"], values: [0, 2, 5] },
  { name: "기간", labels: ["설계", "구축", "검증"], values: [2, 3, 2] },
], { colors: [C.bg, C.subtitleOrange], showValues: false, showLegend: false,
     raw: { catAxisOrientation: "maxMin", valAxisTitle: "주차", showValAxisTitle: true } });
```

## 4. AWS icons

```bash
# names: set/name, one line per match
python3 "$SKILL_DIR/../aws-diagram/scripts/find_icon.py" cloudfront alb eks
# PNG files into icons/, next to build_<deck>.js: <set>-<name>.png
uv run --no-project --with playwright==1.64.1 --with pillow python -B "$SKILL_DIR/../aws-infographic/scripts/icon_png.py" \
  icons --theme dark service/Amazon-CloudFront service/Elastic-Load-Balancing group/AWS-Cloud_32_Dark
```

- `--theme dark` for the black theme, `--theme light` for the white one. Dark lightens squid-ink glyphs (`resource/*` icons such as `resource/Users`); icons with their own tile keep their colors.
- In the build: `const icon = (ref) => ({ png: "icons/" + ref.replace("/", "-") + ".png", ref: ref });`
- One icon is 0.30 to 0.60 design units wide. A picture named `icon:` that is wider than 1.2 in on the slide is an error in `check_deck.py`: it is a figure, not an icon.

| Icon | Black theme | White theme |
|---|---|---|
| AWS Cloud badge | `group/AWS-Cloud_32_Dark` | `group/AWS-Cloud_32` |
| AgentCore | `agentcore-light/*` (white strokes) | `agentcore-dark/*` (black strokes) |
| `resource/*` (glyph only) | exported with `--theme dark` | exported with `--theme light` |
| `pictogram/*`, `concept/*` (what is not a service) | exported with `--theme dark --bold 2`: the white icon of the same name | exported with `--theme light --bold 2` |
| Service, Region, VPC and subnet icons | the same in both themes | the same in both themes |

The AgentCore set names describe the icon color, not the background: `agentcore-dark` icons are black and disappear on a dark slide.

Pictograms and concept icons are found with `find_icon.py --set pictogram,concept <keyword>`. Write the reference as `pictogram/<name>` or `concept/<theme>-<name>` on both themes: `--theme dark` picks the white twin (`pictogram-dark`, `concept-dark`) and keeps the file name. `--bold 2` doubles their line width and leaves official icons as they are. They are placed at 0.50 to 0.80 design units, larger than a service icon, because the drawing has a margin inside its box. In a diagram, `addNode(s, { ..., icon: icon("pictogram/user-desktop") })` shows a user or a device next to the services.

## 5. Diagram helpers

Paste this block right after the helper block of SKILL.md when a deck has a diagram. `addIcon()` is in the main block.

```javascript
// ── Diagram helpers: paste right after the aws-ppt-skills helper block when a slide has a diagram ──
// Each call draws PowerPoint objects only: shapes with their text inside, lines, text boxes and one picture per
// AWS icon. In PowerPoint every box, label, arrow and icon is selected, moved, recolored or deleted on its own.
// Coordinates are design units like the rest of the build. Each helper returns the geometry of what it drew:
// { x, y, w, h } plus the midpoints of the four sides (l, r, t, b) and the center (c) as [x, y] points for addArrow().

const DG = {                       // AWS architecture group colors: boundaries only, never emphasis
  cloud: THEME === "black" ? "A6ABBE" : "232F3E",
  region: "00A4A6", vpc: "7AA116", public: "7AA116", private: "00A4A6", onprem: "5A6B86",
};
const DG_SZ = AUDIENCE === "large" ? { label: 12, sub: 10.5 } : { label: 10, sub: 9 };

function boxGeo(x, y, w, h) {
  return { x: x, y: y, w: w, h: h, l: [x, y + h / 2], r: [x + w, y + h / 2], t: [x + w / 2, y], b: [x + w / 2, y + h], c: [x + w / 2, y + h / 2] };
}
function textW(t, size) {          // CJK = 1.0, Latin and digits = 0.55 of the font size
  return [...String(t)].reduce((c, ch) => c + (ch.charCodeAt(0) > 0x2E7F ? 1 : 0.55), 0) * (size / 72) * 1.02;
}

// Node: one shape with its text inside (label, optional second line) and an optional AWS icon on its left.
// n = { x, y, w, h, label, sub, icon: { png, ref }, emph: true, shape: "roundRect" | "rect" | "ellipse" | "diamond", size }
// emph draws the border in the accent: one or two focal nodes per diagram. Returns the box geometry.
function addNode(s, n) {
  const shape = n.shape || "roundRect", size = n.size || DG_SZ.label;
  const ic = n.icon ? Math.min(0.44, n.h - 0.16) : 0;
  const runs = [{ text: n.label, options: { color: C.ink, fontSize: size, breakLine: !!n.sub } }];
  if (n.sub) runs.push({ text: n.sub, options: { color: C.slate, fontSize: Math.min(size - 1, DG_SZ.sub) } });
  const opts = {
    shape: shape, x: n.x, y: n.y, w: n.w, h: n.h,
    fill: { color: C.bgCard }, line: { color: n.emph ? C.subtitleOrange : C.hairline, width: n.emph ? 1.5 : 0.75 },
    fontFace: FONT, align: ic ? "left" : "center", valign: "middle", lineSpacingMultiple: 1.15,
    margin: [ic ? (0.10 + ic + 0.10) * 72 : 4, 4, 2, 2],               // points: left, right, bottom, top
  };
  if (shape === "roundRect") opts.rectRadius = 0.06;
  s.addText(runs, opts);
  if (n.icon) addIcon(s, { png: n.icon.png, ref: n.icon.ref, x: n.x + 0.10, y: n.y + (n.h - ic) / 2, size: ic, alt: n.label });
  return boxGeo(n.x, n.y, n.w, n.h);
}

// AWS service in architecture style: the icon with its name under it, no card.
// v = { x, y, icon: { png, ref }, label, sub, size: 0.50, w: 1.30 }   x, y = top-left corner of the icon,
// w = width of the label, centered under the icon. Returns the icon's geometry; .bottom is the y under the label.
function addService(s, v) {
  const size = v.size ?? 0.50, w = v.w ?? 1.30, h = v.sub ? 0.40 : 0.24;
  addIcon(s, { png: v.icon.png, ref: v.icon.ref, x: v.x, y: v.y, size: size, alt: v.label });
  const runs = [{ text: v.label, options: { color: C.charcoal, fontSize: DG_SZ.label, breakLine: !!v.sub } }];
  if (v.sub) runs.push({ text: v.sub, options: { color: C.slate, fontSize: DG_SZ.sub } });
  s.addText(runs, { x: v.x + size / 2 - w / 2, y: v.y + size + 0.04, w: w, h: h, fontFace: FONT, align: "center", valign: "middle", lineSpacingMultiple: 1.1, margin: 0 });
  const g = boxGeo(v.x, v.y, size, size);
  g.bottom = v.y + size + 0.04 + h;
  return g;
}

// Boundary around nodes: AWS Cloud, Region, VPC, a subnet, on-premises, or a plain boundary.
// g = { x, y, w, h, label, kind: "cloud" | "region" | "vpc" | "public" | "private" | "onprem" | "plain", icon: { png, ref } }
// Call it before the nodes it holds, outer group first, so the nodes stay on top. Returns the box geometry.
function addGroup(s, g) {
  const kind = g.kind || "plain", color = DG[kind] || C.steel;
  const box = { x: g.x, y: g.y, w: g.w, h: g.h,
    line: { color: color, width: kind === "plain" ? 0.75 : 1.25, dashType: kind === "region" || kind === "plain" ? "dash" : "solid" } };
  if (kind === "public" || kind === "private") box.fill = { color: color, transparency: 86 };
  s.addShape("rect", box);
  const ic = g.icon ? 0.22 : 0;
  if (g.icon) addIcon(s, { png: g.icon.png, ref: g.icon.ref, x: g.x + 0.06, y: g.y + 0.06, size: ic, alt: g.label || kind });
  if (g.label) s.addText(g.label, { x: g.x + 0.06 + (ic ? ic + 0.06 : 0.04), y: g.y + 0.06, w: g.w - ic - 0.24, h: 0.22,
    fontFace: FONT, fontSize: DG_SZ.sub, color: kind === "plain" ? C.slate : color, valign: "middle", lineSpacingMultiple: 1.0, margin: 0 });
  return boxGeo(g.x, g.y, g.w, g.h);
}

// Arrow from one point to another: one PowerPoint line per segment, the arrowhead on the last one.
// a = { from: [x, y], to: [x, y], via: "h" | "v" | "hvh" | "vhv", mid, label, labelFill, emph: true, dashed: true, both: true, head: false, color, width }
//   via        bends the arrow at right angles: "h" runs horizontally first, "v" vertically first; "hvh" and "vhv"
//              bend twice, halfway or at a.mid (an x for "hvh", a y for "vhv"). Without via: one straight line.
//   head       false draws a plain line (a lifeline, an axis); both: true puts an arrowhead on each end.
//   label      sits above the longest horizontal segment, or to the right of the longest vertical one.
//   labelFill  a color behind the label (C.bg) when a line passes under it; leave it out over a tinted group.
// Returns the points the arrow runs through.
function addArrow(s, a) {
  const [x1, y1] = a.from, [x2, y2] = a.to, pts = [a.from];
  if (a.via === "h") pts.push([x2, y1]);
  else if (a.via === "v") pts.push([x1, y2]);
  else if (a.via === "hvh") { const m = a.mid ?? (x1 + x2) / 2; pts.push([m, y1], [m, y2]); }
  else if (a.via === "vhv") { const m = a.mid ?? (y1 + y2) / 2; pts.push([x1, m], [x2, m]); }
  pts.push(a.to);
  const segs = [];
  for (let i = 0; i < pts.length - 1; i++) {
    const [ax, ay] = pts[i], [bx, by] = pts[i + 1];
    if (Math.abs(bx - ax) > 0.005 || Math.abs(by - ay) > 0.005) segs.push([ax, ay, bx, by]);
  }
  const color = a.color || (a.emph ? C.subtitleOrange : C.slate), width = a.width || (a.emph ? 1.5 : 1.0);
  segs.forEach(([ax, ay, bx, by], i) => {
    const line = { color: color, width: width, dashType: a.dashed ? "dash" : "solid" };
    if (i === segs.length - 1 && a.head !== false) line.endArrowType = "triangle";
    if (i === 0 && a.both) line.beginArrowType = "triangle";
    s.addShape("line", { x: Math.min(ax, bx), y: Math.min(ay, by), w: Math.abs(bx - ax), h: Math.abs(by - ay), flipH: bx < ax, flipV: by < ay, line: line });
  });
  if (a.label && segs.length) {
    const len = ([ax, ay, bx, by]) => Math.abs(bx - ax) + Math.abs(by - ay);
    const [ax, ay, bx, by] = segs.reduce((m, g) => (len(g) > len(m) ? g : m));
    const w = textW(a.label, DG_SZ.sub) + 0.16, mx = (ax + bx) / 2, my = (ay + by) / 2;
    const flat = Math.abs(bx - ax) >= Math.abs(by - ay);
    const label = { x: flat ? mx - w / 2 : mx + 0.05, y: flat ? my - 0.24 : my - 0.11, w: w, h: 0.22,
      fontFace: FONT, fontSize: DG_SZ.sub, color: a.emph ? C.subtitleOrange : C.slate, align: flat ? "center" : "left", valign: "middle", lineSpacingMultiple: 1.0, margin: 0 };
    if (a.labelFill) label.fill = { color: a.labelFill };
    s.addText(a.label, label);
  }
  return pts;
}
```

What each helper leaves in the file:

| Helper | PowerPoint objects | What the user can change |
|---|---|---|
| `addNode()` | one shape holding its own text, plus one icon picture when `icon` is set | text, size, fill, border; the box and its text move together |
| `addService()` | one icon picture and one text box | position, size, label; the icon can be swapped |
| `addGroup()` | one rectangle, one text box, one badge icon picture | border, dash, tint, label |
| `addArrow()` | one line per segment, one text box for the label | ends, weight, dash, color, each bend |

The lines are not glued to the boxes: a box that is moved leaves its arrows where they were, and the arrows are moved after it.

## 6. AWS architecture

1. List the services and look up every icon name with `find_icon.py`. Export the icons (§4).
2. Draw the groups first, outer to inner: `cloud`, then `region`, `vpc`, then `public` and `private` subnets. Leave 0.20 between a group and the group inside it, and 0.40 at the top for the badge and the label.
3. Place the services with `addService()` (icon 0.50, label under it). Keep icons that an arrow joins on one line: the same `y` for a horizontal path, the same `x` for a vertical one. A column of services needs 1.60 or more.
4. Join them with `addArrow()` from one icon's side to the next icon's side (`a.r` to `b.l`). The main path runs left to right. Use `via` where the path turns; an arrow never crosses an icon or a label.
5. One path or one service carries the accent (`emph: true`). Everything else stays in `C.slate` and the group colors.
6. An arrow label stays clear of group borders. Label the part of the path that lies outside or inside the groups, not the arrow that crosses them.

| Group | `kind` | Border | Fill | Badge icon |
|---|---|---|---|---|
| AWS Cloud | `cloud` | `#A6ABBE` (black), `#232F3E` (white), solid | none | `group/AWS-Cloud_32_Dark` (black), `group/AWS-Cloud_32` (white) |
| Region | `region` | `#00A4A6`, dashed | none | `group/Region_32` |
| VPC | `vpc` | `#7AA116`, solid | none | `group/Virtual-private-cloud-VPC_32` |
| Public subnet | `public` | `#7AA116`, solid | the border color at 14% | `group/Public-subnet_32` |
| Private subnet | `private` | `#00A4A6`, solid | the border color at 14% | `group/Private-subnet_32` |
| On-premises, data center | `onprem` | `#5A6B86`, solid | none | `group/Corporate-data-center_32` |
| Account, Auto Scaling group, any other boundary | `plain` | `C.steel`, dashed | none | `group/AWS-Account_32`, `group/Auto-Scaling-group_32`, or none |

The group colors are the AWS architecture convention and the one exception to the deck palette: they mark a boundary, not emphasis, so they stay in a deck for 50명 미만 as well.

## 7. Structure diagrams

Pick the form with §3 of `/my-plugins:aws-diagram-design` (§2 above), then build it from these objects. `addGrid()`, `addSteps()`, `addIconRow()` and `addLanes()` are in `../aws-infographic/references/ppt-deck.md` §7; paste that block as well when a slide needs one of them.

| Visual type | Objects |
|---|---|
| Flowchart | `addNode()` per step (`shape: "diamond"` for a decision, `"ellipse"` for start and end), `addArrow()` with `via` for the bends, the branch name as the arrow label |
| Sequence | one `addNode()` per actor in a row, a dashed `addArrow({ head: false })` down from each as its lifeline, one horizontal `addArrow()` per message from top to bottom, replies dashed |
| Timeline, Gantt | `addLanes()`; for milestones on one line: an `addArrow({ head: false })` axis, `ellipse` markers, a text box per milestone |
| Swimlane | one `addGroup({ kind: "plain" })` per lane with the lane name as its label, nodes and arrows inside |
| Layer stack | one `addNode()` per layer, full width, stacked with a 0.08 gap |
| Tree, org chart | `addNode()` per item, `addArrow({ via: "vhv", head: false })` from a parent's bottom to each child's top |
| Loop, cycle | four to six `addNode()` on a ring, `addArrow()` between neighbours with `via` at the corners |
| State | `addNode()` per state (`"ellipse"` for start and end), `addArrow()` with the event as its label |
| ER | one `addGrid()` table per entity, `addArrow({ head: false })` between them with the cardinality as its label |
| Quadrant | two `addArrow()` axes, a text box per quadrant name, an `ellipse` and a text box per item |
| Funnel, pyramid | one `addNode()` per stage, centered, each narrower than the one above |
| Venn | `s.addShape("ellipse", { fill: { color: C.subtitleOrange, transparency: 70 } })` per set, a text box per region |

A form that is not in the table follows the nearest row. Whatever the form, only the objects of §1 are used.

- 12 nodes or fewer on one slide. More than that becomes two slides, never smaller text.
- Labels are noun phrases like the rest of the slide. A node label is one line; a second line goes into `sub`.
- A diagram usually replaces the stat band; give it the full body zone `(0.42, 1.45, 9.16 x 3.50)`.

## 8. Example: an architecture and a flowchart

Behind the two helper blocks. Icons are in `icons/` (§4).

```javascript
// ── Deck content: an AWS architecture and a flowchart, drawn from shapes ──
const icon = (ref) => ({ png: "icons/" + ref.replace("/", "-") + ".png", ref: ref });

let s = newSlide("CONTENT");                        // architecture: groups first, then services, then arrows
addContentHeader(s, "요청 경로", "CloudFront에서 Aurora까지");
const users = addService(s, { x: 0.55, y: 2.95, icon: icon("resource/Users"), label: "사용자", w: 0.90 });
const cf = addService(s, { x: 1.75, y: 2.95, icon: icon("service/Amazon-CloudFront"), label: "CloudFront", w: 1.10 });
addGroup(s, { x: 2.95, y: 1.50, w: 6.63, h: 3.45, kind: "cloud", label: "AWS Cloud",
  icon: icon(THEME === "black" ? "group/AWS-Cloud_32_Dark" : "group/AWS-Cloud_32") });
addGroup(s, { x: 3.15, y: 1.90, w: 6.23, h: 2.90, kind: "vpc", label: "VPC 10.0.0.0/16", icon: icon("group/Virtual-private-cloud-VPC_32") });
addGroup(s, { x: 3.35, y: 2.30, w: 1.80, h: 2.30, kind: "public", label: "Public subnet", icon: icon("group/Public-subnet_32") });
addGroup(s, { x: 5.35, y: 2.30, w: 3.83, h: 2.30, kind: "private", label: "Private subnet", icon: icon("group/Private-subnet_32") });
const alb = addService(s, { x: 4.00, y: 2.95, icon: icon("service/Elastic-Load-Balancing"), label: "ALB", sub: "HTTPS 443" });
const eks = addService(s, { x: 6.05, y: 2.95, icon: icon("service/Amazon-Elastic-Kubernetes-Service"), label: "Amazon EKS", sub: "Pod 12개" });
const db = addService(s, { x: 8.00, y: 2.95, icon: icon("service/Amazon-Aurora"), label: "Aurora", sub: "Writer 1, Reader 2" });
addArrow(s, { from: users.r, to: cf.l, label: "HTTPS" });
addArrow(s, { from: cf.r, to: alb.l, emph: true });                 // crosses three group borders: no label here
addArrow(s, { from: alb.r, to: eks.l });
addArrow(s, { from: eks.r, to: db.l, label: "3306", dashed: true });
s.addNotes(["요청은 사용자에서 CloudFront를 거쳐 VPC 안의 ALB로 들어옵니다.",
  "ALB는 Public subnet에 있고 Pod와 Aurora는 Private subnet에 있습니다.",
  "주황색 화살표가 외부에서 들어오는 구간입니다.",
  "이 그림의 상자와 화살표, 아이콘은 PowerPoint에서 하나씩 고칠 수 있습니다."]);

s = newSlide("CONTENT");                            // flowchart: nodes, a decision, arrows that bend
addContentHeader(s, "배포 판단 흐름", "검사 결과에 따른 분기");
const push = addNode(s, { x: 0.60, y: 2.55, w: 1.70, h: 0.70, label: "변경 사항 Push" });
const test = addNode(s, { x: 2.80, y: 2.55, w: 1.70, h: 0.70, label: "테스트 실행", sub: "단위, 통합" });
const gate = addNode(s, { x: 5.00, y: 2.35, w: 1.60, h: 1.10, label: "통과 여부", shape: "diamond", emph: true });
const stage = addNode(s, { x: 7.40, y: 1.60, w: 1.90, h: 0.70, label: "스테이징 배포", icon: icon("service/Amazon-Elastic-Kubernetes-Service") });
const tell = addNode(s, { x: 7.40, y: 3.50, w: 1.90, h: 0.70, label: "작성자 알림" });
addArrow(s, { from: push.r, to: test.l });
addArrow(s, { from: test.r, to: gate.l });
addArrow(s, { from: gate.t, to: stage.l, via: "v", label: "통과", emph: true });
addArrow(s, { from: gate.b, to: tell.l, via: "v", label: "실패" });
addArrow(s, { from: tell.b, to: push.b, via: "vhv", mid: 4.60, label: "수정 후 다시 Push", dashed: true });
s.addNotes(["변경 사항을 Push하면 테스트가 실행됩니다.",
  "테스트를 통과하면 스테이징에 배포합니다.",
  "실패하면 작성자에게 알리고 수정한 뒤 다시 Push합니다.",
  "마름모가 이 흐름에서 판단이 일어나는 지점입니다."]);

pres.writeFile({ fileName: "diagram_raw.pptx" });
```

## 9. QA

- `check_deck.py`: every chart has an embedded workbook; a picture is an `icon:` picture of icon size or a `photo:` picture, and anything else is an error (an SVG inside a picture, a picture with any other name, an icon wider than 1.2 in). A `photo:` picture is listed as a warning so that the report names it.
- Open the rendered slide: arrows end on the edge of a node and cross no icon or label, labels fit their boxes, one focal accent, group borders nest without touching.
- Colors match the theme: no dark label and no black-stroke AgentCore icon on the black theme, and the AWS Cloud badge is the one for that theme (§4).
- Every AWS service has its official icon; none is drawn from shapes.
- Whether each box, arrow and icon is selected on its own in PowerPoint is confirmed by the user who opens the file. Say so in the final answer.
