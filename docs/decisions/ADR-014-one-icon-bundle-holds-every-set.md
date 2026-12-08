# ADR-014: One icon bundle holds every icon set, and the subject decides the set

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

---

<a id="english"></a>

# English

## Status
Accepted (2026-12-08). Extends the icon bundle of aws-diagram that
[ADR-002](ADR-002-merge-four-plugins-into-one.md) brought in; no earlier decision is replaced.

## Context
`skills/aws-diagram/assets/icons.json` held only official AWS icons: 307 service, 47 resource, 15 group, 25 category
and 23 AgentCore icons. Four skills read it: aws-diagram and aws-diagram-design through `embed.py`
(`bundle:<set>/<name>`), aws-infographic through `infokit.py`, and aws-ppt-skills through `icon_png.py`.

Figures also show what is not an AWS service: a user, a device, a company's data center, a document, cost, security,
an industry. The bundle had nothing for those, so a figure either borrowed a service icon that looks similar (a
service the architecture does not use then appears in it) or drew a plain shape. The author put together a kit of AWS
pictograms (227, each in a dark-line and a white-line file) and concept icons by topic (159 names in 11 topics) and
asked for one rule in every skill that draws: "서비스는 공식 아이콘, 서비스가 아닌 것은 픽토그램과 주제별 아이콘"
(a service takes the official icon; what is not a service takes a pictogram or a concept icon).

Two more facts came up while doing it. The bundle was behind the official release that aws-diagram-design already
ships (07312026): 11 services and 419 resources of that release were missing. And `build_bundle.py` read source
folders that are not in the repository, so a run without them replaced the bundle with an empty one.

## Options Considered

### Option 1: A second bundle file for the pictograms and concept icons
- **Pros**: the official bundle keeps its size; the icons without a license file sit in a file of their own
- **Cons**: `find_icon.py`, `embed.py`, `infokit.py`, `pptkit.py` and `icon_png.py` each need a second path and a
  rule for which file a reference belongs to; the installed copy grows by the same amount either way

### Option 2: Loose SVG files in each skill that draws
- **Pros**: files that can be opened and compared one by one
- **Cons**: 772 files, copied four times or read across skills by path; no lookup by keyword; the dark-background
  twin of an icon has to be found by file name in every skill

### Option 3: The same bundle, four new sets, and a build script that only adds
- **Pros**: one lookup (`find_icon.py`), one reference form (`<set>/<name>`), and every reader works with the path it
  already has; the choice of the white icon on a dark background is made in one place
- **Cons**: the bundle grows from 1.9 MB to 4.6 MB; one file holds icons under two kinds of terms; a change of the
  bundle cannot be read in a diff

## Decision
Option 3.

- **The subject decides the set.** An AWS service takes `service/<name>` (a resource inside a service
  `resource/<name>`). What is not a service takes `pictogram/<name>` or `concept/<topic>-<name>`. A service is never
  drawn as a pictogram, and a service icon never stands for something that is not that service. The rule is written
  into aws-diagram, aws-infographic, aws-ppt-skills, aws-diagram-design and the figure document of aws-blog-skills.
- **Sets.** `pictogram` and `pictogram-dark` (227 names each), `concept` and `concept-dark` (159 names each). A
  `-dark` set is named after the background it is for and holds white icons, like the `_Dark` group icons; the names
  in a pair of sets are equal. `agentcore-dark` keeps its older meaning (dark strokes for a light background).
- **One reference in a page.** `infokit.icon_source()` picks the `-dark` twin on the dark theme, so a page module and
  a deck write `pictogram/...` and `concept/...` for both themes.
- **Lookup.** `find_icon.py` without `--set` lists official icons first and leaves the `-dark` twins out;
  `--set pictogram,concept <keyword>` searches only those sets.
- **The build only adds.** `build_bundle.py` reads the bundle first. `--official` adds the service and resource names
  the bundle lacks from `skills/aws-diagram-design/assets/aws-icons/` (the latest release in the repository);
  `--kit <folder>` writes the four kit sets anew. It stops without writing when an entry outside the four kit sets
  would change or disappear, when a source SVG holds a script, an external reference or an embedded image, and when
  the light and dark pictogram names differ. Without an option it lists the sets and writes nothing.
- **Line width is set in the output, never in the bundle.** A pictogram's line is 2 px on a 200 px box, so 0.4 px at
  40 px. `embed.py --bold N` and `icon_png.py --bold N` (1 to 4) multiply the `stroke-width` of the four line sets;
  `Doc.icon()` chooses the factor that gives a line of about 1.5 px at the drawn size. Official icons are never
  redrawn.
- **Left out.** The kit's products, services and categories (line icons of 2019 and 2020), its logos, and its copy of
  the official icon package 07312025, which is older than the release in the repository. The kit itself is not in the
  repository.

Four points are the maintainer's additions, not something the author asked for: official icons first in a search
without `--set`, the automatic line width of `Doc.icon()`, `--bold` in `embed.py`, and the deck helper
`addIconTiles()`.

## Consequences

### Positive
- A figure can show a user, a device or a concept without borrowing a service icon, in all four drawing skills, with
  one lookup and one reference form
- The white icon for a dark background is chosen by the theme, so a page module has no theme branch for icons
- The bundle holds every service and resource icon of the release in the repository (318 and 466)
- A build run can no longer empty the bundle or change an icon that existing figures refer to; both are tested

### Negative
- The installed copy grows by about 2.9 MB (bundle 1.9 MB to 4.6 MB)
- The pictograms and concept icons come without a license file; `third_party/THIRD_PARTY_LICENSES-aws-diagrams.md`
  says so, and they are not covered by the MIT license of the repository
- `--kit` needs the kit folder, which only the author has; without it the four sets can be kept but not rebuilt
- 105 of the 772 kit entries are derived, not source files: where the kit has an icon in one line color only, the
  other one is made by replacing the line color (93 white and 12 dark concept icons). Two wide travel illustrations
  keep dark purple parts and are dim on a dark background
- Eight pictograms carry another company's mark and seven have no name (`artboard-*`); the skills do not point at
  them, and the lookup still lists them
- Names are English, so a Korean keyword finds nothing in these sets

## References
- `skills/aws-diagram/SKILL.md` and `references/diagram_guide.md` (the rule, the sets, lookup, dark backgrounds)
- `skills/aws-diagram/scripts/build_bundle.py`, `find_icon.py`, `embed.py`
- `skills/aws-infographic/scripts/infokit.py` (`icon_source`, `line_bold`), `icon_png.py`, `pptkit.py`
- `skills/aws-ppt-skills/SKILL.md` ("Pictograms and concept icons", `addIconTiles()`)
- `skills/aws-diagram-design/references/primitive-aws-icons.md`, `skills/aws-blog-skills/references/diagrams.md`
- `third_party/THIRD_PARTY_LICENSES-aws-diagrams.md` (terms of the icons)
- `tests/structure/test-aws-diagram.sh`

---

<a id="korean"></a>

# 한국어

## 상태
채택(2026-12-08). [ADR-002](ADR-002-merge-four-plugins-into-one.md)로 들어온 aws-diagram의 아이콘 번들을 넓힌다. 바뀌는
이전 결정은 없다.

## 배경
`skills/aws-diagram/assets/icons.json`에는 공식 AWS 아이콘만 있었다. 서비스 307개, 리소스 47개, 그룹 15개, 분류 25개,
AgentCore 23개다. 네 개 skill이 이 파일을 읽는다. aws-diagram과 aws-diagram-design은 `embed.py`로
(`bundle:<세트>/<이름>`), aws-infographic은 `infokit.py`로, aws-ppt-skills는 `icon_png.py`로 읽는다.

그림에는 AWS 서비스가 아닌 것도 나온다. 사용자, 단말, 회사의 데이터 센터, 문서, 비용, 보안, 산업이 그렇다. 번들에
그런 아이콘이 없어서 그림은 비슷해 보이는 서비스 아이콘을 빌리거나(그러면 쓰지 않는 서비스가 구성도에 나타난다)
단순한 도형으로 그렸다. 저자가 AWS 픽토그램(227개, 어두운 선과 흰 선 파일이 한 쌍)과 주제별 아이콘(11개 주제,
159개 이름)을 묶은 키트를 만들었고, 그리는 skill 전체에 규칙 하나를 넣어 달라고 요청했다. "서비스는 공식 아이콘,
서비스가 아닌 것은 픽토그램과 주제별 아이콘"이다.

작업하면서 두 가지를 더 확인했다. 번들이 aws-diagram-design에 이미 들어 있는 공식 릴리스(07312026)보다 뒤처져
그 릴리스의 서비스 11개와 리소스 419개가 없었다. 그리고 `build_bundle.py`는 저장소에 없는 원본 폴더를 읽었기
때문에 그 폴더 없이 실행하면 번들을 빈 파일로 바꿨다.

## 검토한 옵션

### 옵션 1: 픽토그램과 주제별 아이콘을 두 번째 번들 파일에 넣기
- **장점**: 공식 번들의 크기가 그대로다. 라이선스 파일이 없는 아이콘이 별도 파일에 있다
- **단점**: `find_icon.py`, `embed.py`, `infokit.py`, `pptkit.py`, `icon_png.py`마다 두 번째 경로와 참조가 어느
  파일에 속하는지 정하는 규칙이 필요하다. 설치본은 어느 쪽이든 같은 만큼 커진다

### 옵션 2: 그리는 skill마다 SVG 파일로 넣기
- **장점**: 파일을 하나씩 열어 보고 비교할 수 있다
- **단점**: 파일이 772개이고 네 번 복사하거나 skill 사이를 경로로 읽어야 한다. 키워드로 찾을 수 없다. 어두운
  배경용 아이콘을 skill마다 파일 이름으로 찾아야 한다

### 옵션 3: 같은 번들에 세트 넷을 더하고, 빌드 스크립트는 더하기만 하기
- **장점**: 찾는 방법(`find_icon.py`)과 참조 형식(`<세트>/<이름>`)이 하나이고, 읽는 쪽은 쓰던 경로를 그대로 쓴다.
  어두운 배경에서 흰 아이콘을 고르는 일을 한 곳에서 한다
- **단점**: 번들이 1.9 MB에서 4.6 MB로 커진다. 한 파일에 조건이 다른 두 종류의 아이콘이 들어간다. 번들의 변경은
  diff로 읽을 수 없다

## 결정
옵션 3을 택한다.

- **대상이 세트를 정한다.** AWS 서비스는 `service/<이름>`을 쓴다(서비스 안의 리소스는 `resource/<이름>`). 서비스가
  아닌 것은 `pictogram/<이름>`이나 `concept/<주제>-<이름>`을 쓴다. 서비스를 픽토그램으로 그리지 않고, 서비스
  아이콘으로 그 서비스가 아닌 것을 나타내지 않는다. 이 규칙을 aws-diagram, aws-infographic, aws-ppt-skills,
  aws-diagram-design과 aws-blog-skills의 그림 문서에 적었다.
- **세트.** `pictogram`과 `pictogram-dark`(이름 227개씩), `concept`과 `concept-dark`(이름 159개씩)다. `-dark` 세트는
  쓰일 배경의 이름을 딴 것이어서 흰 아이콘이 들어 있다(`_Dark` 그룹 아이콘과 같다). 짝이 되는 두 세트의 이름은
  같다. `agentcore-dark`는 이전 뜻(밝은 배경용 어두운 선)을 그대로 둔다.
- **장에는 참조를 하나만 적는다.** `infokit.icon_source()`가 다크 테마에서 `-dark` 세트를 고르므로 장 모듈과 덱은
  두 테마 모두 `pictogram/...`, `concept/...`로 적는다.
- **찾기.** `--set` 없는 `find_icon.py`는 공식 아이콘을 먼저 보여 주고 `-dark` 세트를 뺀다.
  `--set pictogram,concept <키워드>`는 그 세트만 찾는다.
- **빌드는 더하기만 한다.** `build_bundle.py`는 번들을 먼저 읽는다. `--official`은 번들에 없는 서비스와 리소스
  이름만 `skills/aws-diagram-design/assets/aws-icons/`(저장소에 있는 최신 릴리스)에서 더한다. `--kit <폴더>`는 키트
  세트 넷을 새로 쓴다. 키트 세트 밖의 항목이 바뀌거나 사라지게 될 때, 원본 SVG에 스크립트나 외부 참조나 내장
  이미지가 있을 때, 픽토그램의 밝은 쪽과 어두운 쪽 이름이 다를 때는 쓰지 않고 멈춘다. 옵션 없이 실행하면 세트
  목록만 보여 주고 아무것도 쓰지 않는다.
- **선 굵기는 번들이 아니라 결과물에서 정한다.** 픽토그램의 선은 200px 상자에서 2px이므로 40px로 그리면 0.4px다.
  `embed.py --bold N`과 `icon_png.py --bold N`(1~4)이 선 세트 넷의 `stroke-width`를 곱한다. `Doc.icon()`은 그리는
  크기에서 선이 1.5px쯤 되는 배수를 고른다. 공식 아이콘은 다시 그리지 않는다.
- **넣지 않은 것.** 키트의 products, services, categories(2019~2020년 선 아이콘), 로고, 그리고 저장소의 릴리스보다
  오래된 공식 아이콘 패키지 07312025 사본이다. 키트 자체는 저장소에 넣지 않는다.

네 가지는 저자가 요청한 것이 아니라 유지보수자가 더한 것이다. `--set` 없는 검색에서 공식 아이콘을 먼저 보여 주는
순서, `Doc.icon()`의 자동 선 굵기, `embed.py`의 `--bold`, 덱 헬퍼 `addIconTiles()`다.

## 영향

### 긍정적
- 그리는 skill 넷 모두에서 서비스 아이콘을 빌리지 않고 사용자, 단말, 개념을 그린다. 찾는 방법과 참조 형식은
  하나다
- 어두운 배경용 흰 아이콘을 테마가 고르므로 장 모듈에 아이콘 때문에 테마를 나누는 코드가 없다
- 번들에 저장소에 있는 릴리스의 서비스와 리소스 아이콘이 모두 들어 있다(318개와 466개)
- 빌드를 실행해도 번들이 비거나 기존 그림이 참조하는 아이콘이 바뀌지 않는다. 둘 다 테스트한다

### 부정적
- 설치본이 약 2.9 MB 커진다(번들 1.9 MB에서 4.6 MB)
- 픽토그램과 주제별 아이콘에는 라이선스 파일이 없다. `third_party/THIRD_PARTY_LICENSES-aws-diagrams.md`에 그렇게
  적었고, 저장소의 MIT 라이선스가 적용되지 않는다
- `--kit`에는 저자만 가진 키트 폴더가 필요하다. 폴더가 없으면 세트 넷을 유지할 수는 있어도 다시 만들 수는 없다
- 키트 항목 772개 가운데 105개는 원본 파일이 아니라 만든 것이다. 키트에 한 가지 선 색만 있는 아이콘은 선 색을
  바꿔 다른 쪽을 만든다(주제별 아이콘의 흰색 93개, 어두운 색 12개). 가로로 긴 여행 그림 둘은 짙은 보라색 부분이
  남아 어두운 배경에서 흐리다
- 픽토그램 8개에 다른 회사의 상표가 있고 7개는 이름이 없다(`artboard-*`). skill은 이 아이콘을 가리키지 않지만
  검색 결과에는 나온다
- 이름이 영어여서 한국어 키워드로는 이 세트에서 찾지 못한다

## 참고 자료
- `skills/aws-diagram/SKILL.md`와 `references/diagram_guide.md`(규칙, 세트, 찾기, 어두운 배경)
- `skills/aws-diagram/scripts/build_bundle.py`, `find_icon.py`, `embed.py`
- `skills/aws-infographic/scripts/infokit.py`(`icon_source`, `line_bold`), `icon_png.py`, `pptkit.py`
- `skills/aws-ppt-skills/SKILL.md`("Pictograms and concept icons", `addIconTiles()`)
- `skills/aws-diagram-design/references/primitive-aws-icons.md`, `skills/aws-blog-skills/references/diagrams.md`
- `third_party/THIRD_PARTY_LICENSES-aws-diagrams.md`(아이콘의 사용 조건)
- `tests/structure/test-aws-diagram.sh`
