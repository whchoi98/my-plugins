# ADR-012: A deck's diagrams are drawn from shapes, not placed as pictures

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

---

<a id="english"></a>

# English

## Status
Accepted (2026-11-29). Extends the rule of [ADR-006](ADR-006-infographic-editable-deck.md) from the deck of an
infographic to every deck of aws-ppt-skills.

## Context
aws-ppt-skills put a diagram on a slide as one picture. `/my-plugins:aws-diagram` or
`/my-plugins:aws-diagram-design` wrote an SVG, `svg_to_png.py` rendered a PNG, `addDiagram()` placed the PNG and
`apply_template.py` embedded the SVG next to it. PowerPoint showed the vector, and the person who got the deck could
not change a label, move a box or swap an icon without redrawing the figure.

Since ADR-006 the deck that aws-infographic builds had the opposite rule: text boxes, shapes, native tables, native
charts and one PNG per AWS icon, checked by `check_editable.py`. The author then asked for the same in every deck:
a diagram is not placed as a PNG or an SVG, it is made of shapes and AWS icons so that it can be edited.

## Options Considered

### Option 1: Keep the SVG picture and rely on PowerPoint's "Convert to Shape"
- **Pros**: no change; the diagram skills keep their full layout quality
- **Cons**: the conversion is a manual step in desktop PowerPoint only, gives hundreds of ungrouped paths with text
  split into fragments, and is not what the request asks for

### Option 2: Convert the SVG into shapes with a script
- **Pros**: deterministic; any diagram the two skills draw would carry over
- **Cons**: an SVG holds paths and absolutely placed text, not boxes that own their label, so the result is editable
  only in name (the finding of ADR-006, option 2); icons would become path soup; a second renderer to maintain

### Option 3: Draw the diagram with deck helpers, and make the lint refuse a picture
- **Pros**: a node is one shape with its text inside, an arrow is a line with an arrowhead, an icon is one picture,
  so each is selected and changed on its own; the deck's palette and type scale apply; `deck_to_html.py` already
  carries shapes, lines, arrowheads, dashes and tints, so the HTML deck needs no change; one check script enforces it
- **Cons**: the model lays the diagram out by coordinates, without the layout help of the diagram skills; arrows are
  not glued to boxes; dense diagrams must be split

## Decision
Option 3.

- `references/diagrams.md` states the rule and carries four helpers in a block pasted after the helper block of
  SKILL.md: `addNode()` (one shape with its text, optional icon), `addService()` (an AWS icon with its label),
  `addGroup()` (AWS Cloud, Region, VPC, subnets, any boundary) and `addArrow()` (one line per segment, bends,
  label). Each returns the geometry of what it drew, so an arrow runs from one node's side to the next.
- The diagram skills stay as sources of knowledge: icon names from `aws-diagram/scripts/find_icon.py`, the choice of
  form from §3 of `aws-diagram-design/SKILL.md`. Nothing they render goes on a slide.
- Icons are PNG pictures exported by `aws-infographic/scripts/icon_png.py` and placed by `addIcon()`, as in ADR-006.
- `check_deck.py` reports a picture as an error unless it is an `icon:` picture up to 1.2 in or a `photo:` picture.
  `addPhoto()` places a screenshot or photo the user supplied; the lint lists it as a warning so the report names it.
- `addDiagram()` leaves the helper block. `svg_to_png.py`, the `svg:` step of `apply_template.py` and the SVG path of
  `deck_to_html.py` are not removed in this change: removing a script or an argument is a MAJOR change in
  `docs/runbooks/release-plugin.md`, and the lint already stops their output. They can go with the next major version.

## Consequences

### Positive
- Every box, label, arrow and icon of a diagram can be selected, moved, retyped or deleted in PowerPoint
- One rule for all decks: the infographic deck is no longer a special case, and `check_editable.py` only adds that
  such a deck holds no `photo:` picture either
- The HTML deck shows the same diagram from the same objects, and the diagram's text can be searched there

### Negative
- A build script written for 1.13.0 or earlier that calls `addDiagram()` fails `check_deck.py` until its diagrams are
  drawn again from shapes
- Layout is by coordinates: 12 nodes or fewer on a slide, and more become two slides
- A moved box leaves its arrows behind; pptxgenjs writes lines, not connectors bound to shapes
- Icons are raster pictures (256 px by default) and cannot be recolored in PowerPoint
- Three scripts ship code that a new deck does not use until a major version removes it

## References
- `skills/aws-ppt-skills/SKILL.md` ("Charts and Diagrams"), `skills/aws-ppt-skills/references/diagrams.md`
- `skills/aws-ppt-skills/scripts/check_deck.py`, `skills/aws-infographic/scripts/check_editable.py`
- `tests/structure/test-aws-ppt-skills.sh`, `tests/structure/test-aws-infographic.sh`
- [ADR-006](ADR-006-infographic-editable-deck.md), [ADR-007](ADR-007-html-deck-converted-from-pptx.md)

---

<a id="korean"></a>

# 한국어

## 상태
승인됨 (2026-11-29). [ADR-006](ADR-006-infographic-editable-deck.md)의 규칙을 인포그래픽 덱에서 aws-ppt-skills의 모든
덱으로 넓힙니다.

## 배경
aws-ppt-skills는 다이어그램을 그림 한 장으로 슬라이드에 넣었습니다. `/my-plugins:aws-diagram`이나
`/my-plugins:aws-diagram-design`이 SVG를 만들고, `svg_to_png.py`가 PNG로 렌더하고, `addDiagram()`이 PNG를 놓은 뒤
`apply_template.py`가 그 옆에 SVG를 넣었습니다. PowerPoint에서는 벡터로 보였지만, 덱을 받은 사람이 라벨 하나를 고치거나
상자를 옮기거나 아이콘을 바꾸려면 그림을 다시 그려야 했습니다.

aws-infographic이 만드는 덱은 ADR-006부터 반대 규칙을 썼습니다. 텍스트 상자, 도형, PowerPoint 표와 차트, AWS 아이콘마다
PNG 한 개로 만들고 `check_editable.py`로 검사합니다. 이어서 글쓴이가 모든 덱에 같은 방식을 요청했습니다. 다이어그램을 PNG나
SVG 그림으로 넣지 않고, 고칠 수 있도록 도형과 AWS 아이콘으로 만드는 것입니다.

## 검토한 옵션

### 옵션 1: SVG 그림을 유지하고 PowerPoint의 "도형으로 변환"에 맡기기
- **장점**: 바꿀 것이 없음. 다이어그램 skill의 배치 품질을 그대로 씀
- **단점**: 변환은 데스크톱 PowerPoint에서 사람이 해야 하는 단계임. 결과는 묶이지 않은 path 수백 개이고 글자가 조각남.
  요청한 방식이 아님

### 옵션 2: 스크립트로 SVG를 도형으로 변환하기
- **장점**: 결과가 정해져 있음. 두 skill이 그리는 다이어그램을 모두 옮길 수 있음
- **단점**: SVG에는 path와 절대 좌표의 글자가 있을 뿐 라벨을 가진 상자가 없어서, 결과는 이름만 편집 가능함(ADR-006 옵션 2의
  결론). 아이콘이 path 덩어리가 됨. 유지할 렌더러가 하나 더 생김

### 옵션 3: 덱 helper로 다이어그램을 그리고, 그림은 검사에서 거부하기
- **장점**: 노드는 글자를 품은 도형 하나, 화살표는 화살촉이 있는 선, 아이콘은 그림 한 개라서 하나씩 선택해 고칠 수 있음.
  덱의 색과 글자 크기 규칙이 그대로 적용됨. `deck_to_html.py`가 도형, 선, 화살촉, 점선, 옅은 채움을 이미 옮기므로 HTML 덱은
  바꿀 것이 없음. 검사 스크립트 하나로 규칙을 지킴
- **단점**: 모델이 좌표로 배치하므로 다이어그램 skill의 배치 도움을 받지 못함. 화살표가 상자에 붙어 있지 않음. 요소가 많은
  다이어그램은 나눠야 함

## 결정
옵션 3을 택합니다.

- `references/diagrams.md`가 규칙을 적고 helper 네 개를 담습니다. SKILL.md의 helper 블록 뒤에 붙이는 블록입니다.
  `addNode()`(글자를 품은 도형 하나, 필요하면 아이콘), `addService()`(AWS 아이콘과 이름), `addGroup()`(AWS Cloud, Region,
  VPC, 서브넷, 그 밖의 경계), `addArrow()`(구간마다 선 하나, 꺾임, 라벨)입니다. 각 helper는 그린 것의 위치와 네 변의 중점을
  돌려주므로 화살표를 한 노드의 변에서 다음 노드의 변으로 잇습니다.
- 다이어그램 skill은 지식의 출처로 남습니다. 아이콘 이름은 `aws-diagram/scripts/find_icon.py`에서, 어떤 형태로 그릴지는
  `aws-diagram-design/SKILL.md`의 3번에서 얻습니다. 두 skill이 렌더한 것은 슬라이드에 넣지 않습니다.
- 아이콘은 ADR-006과 같이 `aws-infographic/scripts/icon_png.py`가 내보낸 PNG를 `addIcon()`으로 놓습니다.
- `check_deck.py`는 1.2 in 이하의 `icon:` 그림과 `photo:` 그림이 아니면 ERROR로 알립니다. `addPhoto()`는 사용자가 준 화면
  캡처나 사진을 놓고, 검사는 그 그림을 WARN으로 적어 최종 보고에 이름이 남게 합니다.
- `addDiagram()`은 helper 블록에서 뺍니다. `svg_to_png.py`, `apply_template.py`의 `svg:` 단계, `deck_to_html.py`의 SVG
  경로는 이번에 지우지 않습니다. 스크립트나 인자를 지우는 일은 `docs/runbooks/release-plugin.md`에서 MAJOR 변경이고, 그
  결과물은 이미 검사에서 걸립니다. 다음 major 버전에서 함께 지울 수 있습니다.

## 영향

### 긍정적
- 다이어그램의 상자, 라벨, 화살표, 아이콘을 PowerPoint에서 하나씩 선택해 옮기고 고치고 지울 수 있습니다
- 모든 덱이 한 규칙을 씁니다. 인포그래픽 덱은 더 이상 예외가 아니고, `check_editable.py`는 그 덱에 `photo:` 그림도 없다는
  점만 더 확인합니다
- HTML 덱이 같은 개체로 같은 다이어그램을 보여 주고, 다이어그램의 글자를 검색할 수 있습니다

### 부정적
- 1.13.0 이하에서 `addDiagram()`을 부르도록 만든 빌드 스크립트는 다이어그램을 도형으로 다시 그리기 전까지
  `check_deck.py`를 통과하지 못합니다
- 배치를 좌표로 합니다. 한 슬라이드에 노드는 12개까지이고, 더 많으면 두 장으로 나눕니다
- 상자를 옮겨도 화살표는 따라오지 않습니다. pptxgenjs는 도형에 묶인 연결선이 아니라 선을 씁니다
- 아이콘은 래스터 그림(기본 256 px)이라서 PowerPoint에서 색을 바꿀 수 없습니다
- 스크립트 세 개에 새 덱이 쓰지 않는 코드가 major 버전에서 지울 때까지 남습니다

## 참고 자료
- `skills/aws-ppt-skills/SKILL.md`("Charts and Diagrams"), `skills/aws-ppt-skills/references/diagrams.md`
- `skills/aws-ppt-skills/scripts/check_deck.py`, `skills/aws-infographic/scripts/check_editable.py`
- `tests/structure/test-aws-ppt-skills.sh`, `tests/structure/test-aws-infographic.sh`
- [ADR-006](ADR-006-infographic-editable-deck.md), [ADR-007](ADR-007-html-deck-converted-from-pptx.md)
