// Deck content for tests/structure/test-aws-ppt-skills.sh: the design tells a deck may not carry (side accent bar,
// side-tab card, pill badge). The test puts the helper block of skills/aws-ppt-skills/SKILL.md in front of this
// file, so every helper below is the shipped one. Slides 1 to 3 hold what must pass: the cover with its eyebrow,
// the agenda rows, a definition box, a data bar thin enough to look like an accent bar, a number in a circle, a
// label in a box with a small corner radius, and a thick arrow and a thick dashed line beside a label. Slides 4 to
// 11 carry one tell each. Slide 12 closes the deck. Invented text only.
const N = (sl) => sl.addNotes(["노트 첫 문장입니다.", "노트 둘째 문장입니다.", "노트 셋째 문장입니다.", "노트 넷째 문장입니다."]);
const card = (sl) => sl.addShape("rect", { x: 1.0, y: 1.6, w: 3.0, h: 1.2, fill: { color: C.bgCard }, line: { color: C.hairline, width: 0.75 } });
const tell = (title) => { const sl = newSlide("CONTENT"); addContentHeader(sl, title, "DESIGN TELL"); return sl; };
const label = { fontFace: FONT, fontSize: 10, valign: "middle", lineSpacingMultiple: 1.0 };

let s = newSlide("COVER");
addCoverSlide(s, { eyebrow: "design fixture", title: "디자인 규칙 확인", subtitle: "막대와 배지", tagline: "시험용 덱" });
N(s);

s = newSlide("AGENDA");
addAgendaSlide(s, "Design fixture", [
  { num: "01", title: "막대가 없는 줄", meta: "바탕색과 가는 테두리" },
  { num: "02", title: "둘째 줄", meta: "바탕색과 가는 테두리" }]);
N(s);

s = tell("걸리지 않는 것");                                  // slide 3
addDefBox(s, "정의", "정의 상자는 바탕색과 가는 테두리만 가집니다.", 1.45);
addBudgetBars(s, [{ label: "작은 값", fillPct: 0.012, restText: "1%" }, { label: "큰 값", fillPct: 0.8, fillText: "80%" }], { y: 2.9 });
s.addShape("ellipse", { x: 0.5, y: 4.3, w: 0.34, h: 0.34, fill: { color: C.subtitleOrange } });
s.addText("1", { ...label, x: 0.5, y: 4.3, w: 0.34, h: 0.34, align: "center", color: C.onAccent });
s.addText("LABEL", { ...label, shape: "roundRect", rectRadius: 0.05, x: 1.2, y: 4.3, w: 1.2, h: 0.34, align: "center",
  fill: { color: C.bgCard }, line: { color: C.hairline, width: 0.75 }, color: C.subtitleOrange });
s.addShape("line", { x: 3.0, y: 4.2, w: 0, h: 0.5, line: { color: C.subtitleOrange, width: 3, endArrowType: "triangle" } });
s.addText("흐름", { ...label, x: 3.1, y: 4.2, w: 1.0, h: 0.5, color: C.slate });   // as high as the arrow: a plain line here would be a bar beside a text
s.addShape("line", { x: 4.5, y: 4.2, w: 0, h: 0.5, line: { color: C.subtitleOrange, width: 3, dashType: "dash" } });
s.addText("경계", { ...label, x: 4.6, y: 4.2, w: 1.0, h: 0.5, color: C.slate });
N(s);

s = tell("왼쪽 막대"); card(s);                              // slide 4
s.addShape("rect", { x: 1.0, y: 1.6, w: 0.06, h: 1.2, fill: { color: C.subtitleOrange } });
N(s);

s = tell("오른쪽 막대"); card(s);                            // slide 5
s.addShape("rect", { x: 3.94, y: 1.6, w: 0.06, h: 1.2, fill: { color: C.subtitleOrange } });
N(s);

s = tell("위쪽 막대"); card(s);                              // slide 6
s.addShape("rect", { x: 1.0, y: 1.6, w: 3.0, h: 0.06, fill: { color: C.subtitleOrange } });
N(s);

s = tell("한쪽만 굵은 테두리"); card(s);                     // slide 7: a side-tab card drawn with a thick line
s.addShape("line", { x: 1.0, y: 1.6, w: 0, h: 1.2, line: { color: C.subtitleOrange, width: 3 } });
N(s);

s = tell("제목 옆 막대");                                    // slide 8
s.addShape("rect", { x: 0.42, y: 1.6, w: 0.06, h: 0.4, fill: { color: C.subtitleOrange } });
s.addText("막대 옆의 제목", { ...label, x: 0.56, y: 1.6, w: 4.0, h: 0.4, fontSize: 16, color: C.ink });
N(s);

s = tell("글자를 담은 알약");                                // slide 9
s.addText("NEW", { ...label, shape: "roundRect", rectRadius: 0.13, x: 1.0, y: 1.6, w: 0.9, h: 0.26, align: "center",
  fill: { color: C.subtitleOrange }, color: C.onAccent });
N(s);

s = tell("글자 상자를 올린 알약");                           // slide 10
s.addShape("roundRect", { x: 1.0, y: 1.6, w: 1.1, h: 0.28, rectRadius: 0.14, fill: { color: C.bgCard }, line: { color: C.subtitleOrange, width: 0.75 } });
s.addText("STATUS", { ...label, x: 1.0, y: 1.6, w: 1.1, h: 0.28, align: "center", color: C.subtitleOrange });
N(s);

s = tell("넓은 글자 상자 아래의 알약");                      // slide 11: the text box is wider than the capsule and starts inside it
s.addShape("roundRect", { x: 1.0, y: 1.6, w: 1.3, h: 0.28, rectRadius: 0.14, fill: { color: C.bgCard } });
s.addText("EYEBROW", { ...label, x: 1.1, y: 1.6, w: 5.0, h: 0.28, color: C.subtitleOrange });
N(s);

s = newSlide("CLOSING");
addClosingSlide(s, { github: "github.com/example/fixture", tagline: "시험용 덱" });
N(s);
pres.writeFile({ fileName: "tells_raw.pptx" });
