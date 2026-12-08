// Deck content for tests/structure/test-aws-ppt-skills.sh: pictograms and concept icons on a deck. The test puts the
// helper block of skills/aws-ppt-skills/SKILL.md in front of this file, so every helper below is the shipped one.
// An agenda with a pictogram on three of four rows, a card grid with a pictogram on three of four cards, and two
// rows of icon tiles (six across with one service icon among pictograms and concept icons, then three across).
// Invented text only.
const icon = (ref) => ({ png: "icons/" + ref.replace("/", "-") + ".png", ref: ref });
let s = newSlide("COVER");
addCoverSlide(s, { eyebrow: "pictogram fixture", title: "픽토그램 자리 확인", subtitle: "카드, 타일, 아젠다 줄", tagline: "시험용 덱" });
s.addNotes(["표지 노트 첫 문장입니다.", "표지 노트 둘째 문장입니다.", "표지 노트 셋째 문장입니다.", "표지 노트 넷째 문장입니다."]);

s = newSlide("AGENDA");
addAgendaSlide(s, "Pictogram fixture", [
  { num: "01", title: "사용자와 기기", meta: "접속 경로, 단말", icon: icon("pictogram/user-desktop") },
  { num: "02", title: "비용 구조", meta: "요금 항목, 절감 방법", icon: icon("pictogram/cost-optimization") },
  { num: "03", title: "보안 설정", meta: "암호화, 접근 제어", icon: icon("pictogram/enable-security") },
  { num: "04", title: "아이콘이 없는 줄", meta: "기존 모양 그대로" }]);
s.addNotes(["목차 노트 첫 문장입니다.", "목차 노트 둘째 문장입니다.", "목차 노트 셋째 문장입니다.", "목차 노트 넷째 문장입니다."]);

s = newSlide("CONTENT");
addContentHeader(s, "카드의 픽토그램", "4-CARD GRID");
addFourCardGrid(s, [
  { label: "USER", title: "사내 사용자 접속 경로", body: "노트북에서 VPN을 거쳐 접속", icon: icon("pictogram/user-desktop") },
  { label: "COST", title: "월 비용 절감", body: "예약 용량과 Spot 혼합", icon: icon("pictogram/cost-optimization") },
  { label: "SECURITY", title: "저장 데이터 암호화", body: "KMS 키로 암호화", icon: icon("pictogram/enable-security") },
  { label: "STORAGE", title: "아이콘이 없는 카드의 긴 제목 두 줄", body: "기존 모양 그대로" }], { y: 1.50, h: 2.40 });
s.addNotes(["카드 노트 첫 문장입니다.", "카드 노트 둘째 문장입니다.", "카드 노트 셋째 문장입니다.", "카드 노트 넷째 문장입니다."]);

s = newSlide("CONTENT");
addContentHeader(s, "아이콘 타일", "ICON TILES");
addIconTiles(s, [
  { ...icon("pictogram/user-desktop"), name: "사용자", desc: "사내 노트북" },
  { ...icon("pictogram/data-center"), name: "온프레미스", desc: "기존 서버실" },
  { ...icon("service/Amazon-Bedrock"), name: "Amazon Bedrock", desc: "모델 호출" },
  { ...icon("pictogram/cost-optimization"), name: "비용", desc: "월 단위 정산" },
  { ...icon("concept/public-sector-government"), name: "공공", desc: "기관 고객" },
  { ...icon("concept/migration-cost-savings"), name: "절감", desc: "이전 후 비용" }], { y: 1.50, h: 1.50 });
addIconTiles(s, [
  { ...icon("pictogram/enable-security"), name: "보안", desc: "암호화와 접근 제어를 한 화면에서 설정" },
  { ...icon("pictogram/analyze-data"), name: "분석", desc: "로그 조회" },
  { ...icon("concept/storage-s3-bucket"), name: "보관", desc: "장기 보관" }], { y: 3.15, h: 1.50, cols: 3 });
s.addNotes(["타일 노트 첫 문장입니다.", "타일 노트 둘째 문장입니다.", "타일 노트 셋째 문장입니다.", "타일 노트 넷째 문장입니다."]);

s = newSlide("CONTENT");
addContentHeader(s, "아이콘 타일 줄바꿈", "ICON TILES WRAP");
addIconTiles(s, [
  { ...icon("pictogram/user-desktop"), name: "사용자", desc: "사내 노트북" },
  { ...icon("pictogram/data-center"), name: "온프레미스", desc: "기존 서버실" },
  { ...icon("service/Amazon-Bedrock"), name: "Amazon Bedrock", desc: "모델 호출" },
  { ...icon("pictogram/cost-optimization"), name: "비용", desc: "월 단위 정산" },
  { ...icon("concept/public-sector-government"), name: "공공", desc: "기관 고객" },
  { ...icon("concept/migration-cost-savings"), name: "절감", desc: "이전 후 비용" },
  { ...icon("pictogram/enable-security"), name: "보안", desc: "접근 제어" },
  { ...icon("pictogram/analyze-data"), name: "분석", desc: "로그 조회" }]);
s.addNotes(["줄바꿈 노트 첫 문장입니다.", "줄바꿈 노트 둘째 문장입니다.", "줄바꿈 노트 셋째 문장입니다.", "줄바꿈 노트 넷째 문장입니다."]);

s = newSlide("CLOSING");
addClosingSlide(s, { github: "github.com/example/fixture", tagline: "시험용 덱" });
s.addNotes(["마침 노트 첫 문장입니다.", "마침 노트 둘째 문장입니다.", "마침 노트 셋째 문장입니다.", "마침 노트 넷째 문장입니다."]);
pres.writeFile({ fileName: "pictogram_raw.pptx" });
