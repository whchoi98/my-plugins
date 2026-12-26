// Deck content for tests/structure/test-aws-ppt-skills.sh: numbered lists, one item per line, and the icon of a
// card and of a two-column card (user rule of 2026-12-13). The test puts the helper block of
// skills/aws-ppt-skills/SKILL.md in front of this file, so every helper below is the shipped one.
// Slides 2 to 6 are what the helpers make and raise nothing. Slide 7 holds what check_deck.py reports: a bulleted
// list, a list whose numbers are typed into the text, a numbered item that is too long for its card, and one that
// fits by the widths of the font and is too long only with the space LibreOffice adds beside each comma.
// Invented text only.
const icon = (ref) => ({ png: "icons/" + ref.replace("/", "-") + ".png", ref: ref });
let s = newSlide("COVER");
addCoverSlide(s, { eyebrow: "list fixture", title: "번호 목록과 아이콘 자리", subtitle: "한 항목 한 줄", tagline: "시험용 덱" });
s.addNotes(["표지 노트 첫 문장입니다.", "표지 노트 둘째 문장입니다.", "표지 노트 셋째 문장입니다.", "표지 노트 넷째 문장입니다."]);

s = newSlide("AGENDA");
addAgendaSlide(s, "List fixture", [
  { num: "01", title: "과금 방식", meta: "토큰, GPU 시간", icon: icon("pictogram/credit-payment") },
  { num: "02", title: "용량 확보", meta: "예약, 수요 기반", icon: icon("pictogram/schedule-calendar") }]);
s.addNotes(["목차 노트 첫 문장입니다.", "목차 노트 둘째 문장입니다.", "목차 노트 셋째 문장입니다.", "목차 노트 넷째 문장입니다."]);

// slide 3: short items stay in the text column of the card
s = newSlide("CONTENT");
addContentHeader(s, "이름표 카드의 번호 목록", "CARD GRID, TEXT COLUMN");
addCardGrid(s, [
  { label: "API 방식", title: "토큰당 과금", body: ["사용량 만큼 지불", "용량 관리 불필요", "트래픽 비례 비용"], icon: icon("pictogram/credit-payment") },
  { label: "직접 운영", title: "GPU 시간당 과금", body: ["처리량이 단가 결정", "유휴 시간도 비용", "엔진 설정 직접 선택"], icon: icon("pictogram/host") },
  { label: "판단 기준", title: "동시 요청 수", body: ["요청 수 측정", "사용률 확인", "손익 분기 계산"], icon: icon("pictogram/bar-graph") }],
  { y: 1.50, h: 2.40, titleH: 0.46 });
s.addNotes(["카드 노트 첫 문장입니다.", "카드 노트 둘째 문장입니다.", "카드 노트 셋째 문장입니다.", "카드 노트 넷째 문장입니다."]);

// slide 4: one item needs the whole width of its card, so the list of every card takes it
s = newSlide("CONTENT");
addContentHeader(s, "카드 폭을 쓰는 번호 목록", "CARD GRID, CARD WIDTH");
addCardGrid(s, [
  { label: "API 방식", title: "토큰당 과금", body: ["사용량 만큼 지불", "가속기와 추론 엔진은 서비스가 관리", "트래픽 비례 비용"], icon: icon("pictogram/credit-payment") },
  { label: "직접 운영", title: "GPU 시간당 과금", body: ["처리량이 단가 결정", "유휴 시간도 비용", "엔진 설정 직접 선택"], icon: icon("pictogram/host") },
  { label: "판단 기준", title: "동시 요청 수", body: ["요청 수 측정", "사용률 확인", "손익 분기 계산"], icon: icon("pictogram/bar-graph") }],
  { y: 1.50, h: 2.40, titleH: 0.46 });
s.addNotes(["넓은 카드 노트 첫 문장입니다.", "넓은 카드 노트 둘째 문장입니다.", "넓은 카드 노트 셋째 문장입니다.", "넓은 카드 노트 넷째 문장입니다."]);

// slide 5: title cards, a definition and its remark as two plain lines
s = newSlide("CONTENT");
addContentHeader(s, "제목 카드의 두 줄", "TITLE CARDS, PLAIN LINES");
addCardGrid(s, [
  { title: "TTFT", body: ["첫 토큰까지의 시간", "입력 길이에 비례"], icon: icon("pictogram/schedule") },
  { title: "ITL", body: ["토큰 사이의 간격", "체감 출력 속도"], icon: icon("pictogram/dashboard") },
  { title: "TPOT", body: ["출력 토큰 1개당 시간", "Decode 한 번의 길이"], icon: icon("pictogram/schedule-time") }],
  { y: 1.50, h: 1.20, list: false });
s.addNotes(["제목 카드 노트 첫 문장입니다.", "제목 카드 노트 둘째 문장입니다.", "제목 카드 노트 셋째 문장입니다.", "제목 카드 노트 넷째 문장입니다."]);

// slide 6: two-column cards, a service icon in the label row
s = newSlide("CONTENT");
addContentHeader(s, "두 칸 카드의 번호 목록", "2-COL, SERVICE ICON");
add2Col(s,
  { label: "Amazon Bedrock", lines: ["토큰당 과금", "용량 관리 불필요", "모델 교체 간단"], icon: icon("service/Amazon-Bedrock") },
  { label: "Amazon EKS 직접 서빙", lines: ["GPU 시간당 과금", "엔진 설정 직접 선택", "처리량이 단가 결정"], icon: icon("service/Amazon-Elastic-Kubernetes-Service") },
  { y: 1.50, h: 1.90 });
s.addNotes(["두 칸 노트 첫 문장입니다.", "두 칸 노트 둘째 문장입니다.", "두 칸 노트 셋째 문장입니다.", "두 칸 노트 넷째 문장입니다."]);

// slide 7: what the checker reports
s = newSlide("CONTENT");
addContentHeader(s, "검사기가 알리는 목록", "BULLETS, TYPED NUMBERS, LONG ITEMS");
s.addText(["글머리 기호 첫 항목", "글머리 기호 둘째 항목"].map((t) => ({ text: t, options: { bullet: { code: "2022", indent: 12 }, color: C.charcoal } })),
  { x: 0.42, y: 1.50, w: 4.40, h: 0.70, fontFace: FONT, fontSize: SZ.body, color: C.charcoal, valign: "middle", lineSpacingMultiple: 1.5 });
s.addText("1. 손으로 쓴 첫 번호\n2. 손으로 쓴 둘째 번호", { x: 5.00, y: 1.50, w: 4.40, h: 0.70, fontFace: FONT, fontSize: SZ.body, color: C.charcoal, valign: "middle", lineSpacingMultiple: 1.5 });
addCardGrid(s, [
  { label: "LONG", title: "한 줄에 들어가지 않는 항목", body: ["짧은 항목", "응답이 늦어지는 구간을 찾기 위한 요청 경로 전체 단계의 순서별 지연 시간 측정과 기록"] },
  { label: "SPACED", title: "렌더러가 더한 간격으로만 넘는 항목", body: ["짧은 항목", "수집, 색인, 질의, 권한, 로그, 지표, 경보, 비용, 용량 순서 확인"] }],
  { y: 2.40, h: 2.20, titleH: 0.46, icons: false });
s.addNotes(["검사 노트 첫 문장입니다.", "검사 노트 둘째 문장입니다.", "검사 노트 셋째 문장입니다.", "검사 노트 넷째 문장입니다."]);

s = newSlide("CLOSING");
addClosingSlide(s, { github: "github.com/example/fixture", tagline: "시험용 덱" });
s.addNotes(["마침 노트 첫 문장입니다.", "마침 노트 둘째 문장입니다.", "마침 노트 셋째 문장입니다.", "마침 노트 넷째 문장입니다."]);
pres.writeFile({ fileName: "list_raw.pptx" });
