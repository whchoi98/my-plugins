# ADR-013: An infographic also comes as a PowerPoint of the same layout, written from its drawing calls

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

---

<a id="english"></a>

# English

## Status
Accepted (2026-12-05). Adds a third output to aws-infographic. The deck of
[ADR-006](ADR-006-infographic-editable-deck.md) stays as it is.

## Context
aws-infographic delivered two things: the figure (SVG and PNG, dark and light) and a deck that carries the same
content as slides laid out again for a talk (ADR-006: one section per slide, the template of aws-ppt-skills, speaker
notes). After an architecture infographic of four pages the author asked for a third thing: "SVG, PNG와 동일하게 PPT도
만들어주세요", a PowerPoint that looks like the figure and can be edited.

The deck does not answer that request, because its layout is not the figure's. The skill had no other path: the
trigger "인포그래픽을 PPT로" led to the deck only, and the first PowerPoint of the same layout was written from
scratch in that session as a script of that project. The rule of ADR-006 and
[ADR-012](ADR-012-deck-diagrams-drawn-from-shapes.md) still holds: a picture of the infographic on a slide cannot be
edited, so it is not an answer either.

## Options Considered

### Option 1: Place the SVG or PNG of each page on a slide
- **Pros**: identical look with no new code
- **Cons**: nothing can be selected or changed, which is what the request asks for; `check_editable.py` reports it
  as an error; PowerPoint's "Convert to Shape" is a manual step in desktop PowerPoint only (ADR-012, option 1)

### Option 2: Read the built SVG file and convert it into shapes
- **Pros**: works from the file that was already checked; no second run of the page modules
- **Cons**: the file holds serialized results, so the converter would have to read back what `infokit.py` knew when
  it drew: which `<text>` and `<tspan>` elements are one line, their weight and family, the anchor, the theme color
  behind a hex value, which `<image>` with a data URI is which AWS icon. It would follow the way `infokit.py` writes
  SVG and break when that changes; ADR-012 found the same for diagrams (option 2)

### Option 3: Run the page modules again and record the drawing calls
- **Pros**: every call arrives with its resolved arguments (coordinates, theme colors, size, weight, the runs of a
  line, the icon reference), so one call becomes one PowerPoint object at the same place; the SVG the module builds
  is unchanged, so figure and PowerPoint come from the same code; only path data needs a parser; nothing can be
  dropped without the script knowing it
- **Cons**: a second renderer of the `Doc` drawing methods to keep in step with `infokit.py`; SVG that a page adds
  with `Doc.add()` has no call to record; a browser and PowerPoint do not set text the same way

## Decision
Option 3.

- `scripts/pptkit.py` holds `RecDoc`, a subclass of `infokit.Doc` that records `rect`, `circle`, `line`, `path`,
  `text`, `runs` and `icon` and then calls the original method. `use_recorder()` binds it to `infokit.Doc` and to
  the `Doc` name of modules loaded before. `arrow()` and `marker()` draw through `path()`, so they are recorded there.
- `render()` writes one object per record: a rectangle, rounded rectangle or oval for a box, a connector for a
  straight stroke, one freeform shape for any other path (lines, curves and arcs of the path data sampled to short
  segments, one contour per subpath), one text box per line of text with its runs, one PNG picture named
  `icon:<set/name>` per AWS icon. The rectangle that paints the canvas becomes the slide background.
- The canvas maps without a layout step: 1 px is 6350 EMU, so 1920 x 1080 px is a 13.333 x 7.5 in slide and
  1536 x 1920 px a 4:5 slide; a font size in px is half that in pt. Opacity is an alpha value, a dash pattern a
  custom dash relative to the line width, an arrow head a line end. A text box has no wrapping and no margins, and
  its top is the baseline minus the ascent of the face. The body weights are the NanumSquareOTF families and the
  code font is D2Coding, bold where the figure draws it bold.
- Nothing is left out silently. A record without an object (SVG added with `Doc.add()`, path data that cannot be
  read) is listed and the exit code is 3; the file is still written. SKILL.md tells the model to draw such an
  element with the `Doc` methods.
- The file holds only what `check_editable.py` accepts, and step 8 runs that check on it.
- One file per theme, one slide per page: `build/<name>_16x9_{dark,light}.pptx` (4:5 with `--sizes`). The script is
  copied into the work folder with `infokit.py` and `buildkit.py` (step 7) and runs after the figure's QA (step 8)
  with the same page list.

Three points are the maintainer's reading of the request, not something the author stated: the PowerPoint of the
same layout is built for every infographic without a question (the request said "the same as SVG and PNG"), the
deck of step 9 keeps its place, and a line of text is one text box (the alternative, one box per paragraph with
wrapping, moves text when PowerPoint breaks a line elsewhere).

## Consequences

### Positive
- A box, a line, an arrow, a line of text and an icon of the figure can each be selected, moved, retyped, recolored
  or deleted in PowerPoint, and the slide looks like the figure
- No hand work per infographic: the page modules are the only source, and a changed module gives a changed file
- The existing rule needs no exception: no picture of the infographic, icons as `icon:` PNG pictures, one check
  script for both PowerPoint outputs
- The converter is tested without a browser: path data, recording and the written XML are checked from fixtures

### Negative
- `RecDoc` and `render()` change together with the drawing methods of `infokit.Doc`; a new method without them is
  not carried over (the structure test compares the method lists)
- A line of text is its own text box without wrapping, so a retyped paragraph does not flow into the next line
- A bent arrow is a freeform shape, not a connector, so it does not follow a moved box; curves are polylines
- The layout holds only where NanumSquareOTF (the weights in use) and D2Coding are installed; with a substitute
  font text shifts or leaves its box
- The slide keeps the figure's scale: 15 px text is 7.5 pt, so the file is for editing the figure, not for a talk
- python-pptx is needed for step 8, and Playwright when an icon is an SVG; icons are raster pictures
- LibreOffice sets the text slightly wider than PowerPoint, so the render check compares positions, not pixels

## References
- `skills/aws-infographic/SKILL.md` (steps 1, 7, 8 and 10), `skills/aws-infographic/scripts/pptkit.py`
- `skills/aws-infographic/scripts/infokit.py` (`Doc`), `skills/aws-infographic/scripts/check_editable.py`
- `tests/structure/test-aws-infographic.sh`, `tests/fixtures/aws-infographic/`
- [ADR-006](ADR-006-infographic-editable-deck.md), [ADR-012](ADR-012-deck-diagrams-drawn-from-shapes.md)

---

<a id="korean"></a>

# 한국어

## 상태
승인됨 (2026-12-05). aws-infographic에 세 번째 결과물을 더합니다. [ADR-006](ADR-006-infographic-editable-deck.md)의
덱은 그대로 둡니다.

## 배경
aws-infographic의 결과물은 두 가지였습니다. 그림(SVG와 PNG, 다크와 라이트)과, 같은 내용을 발표용으로 다시 배치한
덱입니다(ADR-006: 섹션 하나가 슬라이드 한 장, aws-ppt-skills의 템플릿, 발표자 노트). 네 장짜리 아키텍처 인포그래픽을 만든
뒤 글쓴이가 세 번째를 요청했습니다. "SVG, PNG와 동일하게 PPT도 만들어주세요", 곧 그림과 똑같이 보이면서 고칠 수 있는
PowerPoint입니다.

덱은 배치가 그림과 다르므로 이 요청의 답이 아닙니다. skill에는 다른 경로가 없었습니다. "인포그래픽을 PPT로"라는 요청은
덱으로만 이어졌고, 같은 배치의 첫 PowerPoint는 그 세션에서 해당 프로젝트의 스크립트로 처음부터 작성했습니다. ADR-006과
[ADR-012](ADR-012-deck-diagrams-drawn-from-shapes.md)의 규칙도 그대로입니다. 인포그래픽 그림을 슬라이드에 붙이면 고칠 수
없으므로 그것도 답이 아닙니다.

## 검토한 옵션

### 옵션 1: 장마다 SVG나 PNG를 슬라이드에 넣기
- **장점**: 새 코드 없이 모양이 같음
- **단점**: 요청의 핵심인 선택과 수정을 할 수 없음. `check_editable.py`가 오류로 알림. PowerPoint의 "도형으로 변환"은
  데스크톱 PowerPoint에서 손으로 하는 단계임(ADR-012의 옵션 1)

### 옵션 2: 빌드한 SVG 파일을 읽어 도형으로 변환하기
- **장점**: 이미 검수한 파일에서 출발함. 장 모듈을 다시 실행하지 않음
- **단점**: 파일에는 직렬화한 결과만 있어서, `infokit.py`가 그릴 때 알던 것을 변환기가 되살려야 함. 어느 `<text>`와
  `<tspan>`이 한 줄인지, 굵기와 글꼴, 정렬 기준, hex 값 뒤의 테마 색, data URI를 가진 `<image>`가 어느 AWS 아이콘인지가
  그렇음. `infokit.py`가 SVG를 쓰는 방식에 묶여서 그 방식이 바뀌면 깨짐. ADR-012가 다이어그램에서 확인한 것과 같음(옵션 2)

### 옵션 3: 장 모듈을 다시 실행하면서 그리기 호출을 기록하기
- **장점**: 호출마다 해석이 끝난 인자(좌표, 테마 색, 크기, 굵기, 한 줄의 run, 아이콘 참조)가 들어오므로 호출 하나가 같은
  자리의 PowerPoint 개체 하나가 됨. 모듈이 만드는 SVG는 달라지지 않아 그림과 PowerPoint가 같은 코드에서 나옴. 파서가
  필요한 것은 path data뿐임. 스크립트가 모르는 채로 빠지는 요소가 없음
- **단점**: `Doc`의 그리기 메서드를 한 번 더 구현한 것이라 `infokit.py`와 함께 유지해야 함. 장이 `Doc.add()`로 넣은 SVG는
  기록할 호출이 없음. 브라우저와 PowerPoint는 글자를 똑같이 배치하지 않음

## 결정
옵션 3.

- `scripts/pptkit.py`에 `infokit.Doc`의 하위 클래스 `RecDoc`이 있습니다. `rect`, `circle`, `line`, `path`, `text`, `runs`,
  `icon`을 기록한 다음 원래 메서드를 부릅니다. `use_recorder()`가 `RecDoc`을 `infokit.Doc`과, 먼저 로드된 모듈의 `Doc`
  이름에 연결합니다. `arrow()`와 `marker()`는 `path()`로 그리므로 거기서 기록됩니다.
- `render()`가 기록 하나를 개체 하나로 씁니다. 상자는 사각형, 둥근 사각형, 타원이고, 곧은 선은 연결선, 그 밖의 path는
  자유형 도형 하나입니다(path data의 직선, 곡선, 원호를 짧은 선분으로 나누고 subpath마다 윤곽 하나). 글은 줄마다 run을
  가진 텍스트 상자 하나, AWS 아이콘은 `icon:<set/name>` 이름의 PNG 그림 한 개입니다. 캔버스를 칠하는 사각형은 슬라이드
  배경이 됩니다.
- 캔버스는 배치를 다시 계산하지 않고 옮깁니다. 1 px이 6350 EMU라서 1920 x 1080 px이 13.333 x 7.5 in 슬라이드이고
  1536 x 1920 px이 4:5 슬라이드입니다. 글자 크기는 px 값의 절반이 pt입니다. 불투명도는 alpha 값, 점선은 선 굵기에
  비례하는 사용자 지정 대시, 화살촉은 선 끝 모양으로 씁니다. 텍스트 상자는 줄바꿈과 여백이 없고, 위쪽은 기준선에서
  글꼴의 ascent를 뺀 자리입니다. 본문 굵기는 나눔스퀘어OTF의 굵기별 글꼴이고, 코드 폰트는 D2Coding이며 그림이 굵게
  그리는 곳에서는 굵게 씁니다.
- 말없이 빠지는 요소가 없습니다. 개체로 옮기지 못한 기록(`Doc.add()`로 넣은 SVG, 읽지 못한 path data)은 목록으로 알리고
  종료 코드 3을 냅니다. 파일은 그래도 만듭니다. SKILL.md는 그런 요소를 `Doc`의 메서드로 다시 그리라고 지시합니다.
- 파일에는 `check_editable.py`가 받아들이는 개체만 있고, 8단계에서 그 검사를 실행합니다.
- 테마마다 한 파일이고 장 하나가 슬라이드 한 장입니다. `build/<이름>_16x9_{dark,light}.pptx`이고 4:5는 `--sizes`로
  더합니다. 스크립트는 `infokit.py`, `buildkit.py`와 함께 작업 폴더로 복사하고(7단계), 그림 QA가 끝난 뒤 같은 장 목록으로
  실행합니다(8단계).

다음 세 가지는 글쓴이가 말한 것이 아니고 유지 관리자가 요청을 읽은 방식입니다. 같은 배치의 PowerPoint를 묻지 않고 모든
인포그래픽에 만드는 것(요청이 "SVG, PNG와 동일하게"였음), 9단계의 덱을 그대로 두는 것, 글 한 줄을 텍스트 상자 하나로 두는
것(문단마다 줄바꿈이 켜진 상자 하나로 만들면 PowerPoint가 다른 곳에서 줄을 나눌 때 글이 움직임)입니다.

## 영향

### 긍정적
- 그림의 상자, 선, 화살표, 글 한 줄, 아이콘을 PowerPoint에서 하나씩 선택해 옮기고 고쳐 쓰고 색을 바꾸고 지울 수 있고,
  슬라이드가 그림과 같은 모양임
- 인포그래픽마다 손으로 하는 작업이 없음. 장 모듈이 유일한 원본이고, 모듈을 고치면 파일도 바뀜
- 기존 규칙에 예외가 생기지 않음. 인포그래픽 그림은 넣지 않고, 아이콘은 `icon:` PNG 그림이며, 두 PowerPoint 결과물을
  같은 검사 스크립트로 확인함
- 변환기를 브라우저 없이 테스트함. path data, 기록, 써 넣은 XML을 fixture로 검사함

### 부정적
- `RecDoc`과 `render()`는 `infokit.Doc`의 그리기 메서드와 함께 바뀌어야 함. 메서드만 새로 생기면 옮겨지지 않음(구조
  테스트가 메서드 목록을 비교함)
- 글 한 줄이 줄바꿈 없는 텍스트 상자 하나라서, 문단을 고쳐 써도 다음 줄로 흘러가지 않음
- 꺾인 화살표는 연결선이 아닌 자유형 도형이라 상자를 옮겨도 따라가지 않음. 곡선은 꺾은선으로 옮겨짐
- 나눔스퀘어OTF(쓰인 굵기)와 D2Coding이 설치된 곳에서만 배치가 유지됨. 대체 폰트에서는 글이 밀리거나 상자를 벗어남
- 슬라이드가 그림의 축척을 그대로 가짐. 15 px 글자가 7.5 pt이므로 발표용이 아니고 그림을 고쳐 쓰는 용도임
- 8단계에 python-pptx가 필요하고, 아이콘이 SVG이면 Playwright도 필요함. 아이콘은 래스터 그림임
- LibreOffice는 글자를 PowerPoint보다 조금 넓게 배치하므로, 렌더 확인은 픽셀이 아닌 위치를 비교함

## 참고 자료
- `skills/aws-infographic/SKILL.md` (1, 7, 8, 10단계), `skills/aws-infographic/scripts/pptkit.py`
- `skills/aws-infographic/scripts/infokit.py` (`Doc`), `skills/aws-infographic/scripts/check_editable.py`
- `tests/structure/test-aws-infographic.sh`, `tests/fixtures/aws-infographic/`
- [ADR-006](ADR-006-infographic-editable-deck.md), [ADR-012](ADR-012-deck-diagrams-drawn-from-shapes.md)
