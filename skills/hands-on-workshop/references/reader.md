# 리더 스타일과 과정 형식

## 유지할 시각 구조

| 요소 | 기본값과 역할 |
|---|---|
| 글꼴 | 로컬 NanumSquare Regular/Bold, 본문과 한국어 프롬프트에 사용 |
| 색상 | 남색 `#232f3e`, 강조 주황 `#ff9900`, 링크 파랑 `#0972d3` |
| 왼쪽 목차 | 데스크톱 286px, 과정 그룹, 제목 검색, 읽기 기록 |
| 본문 | 넓은 실습 영역, 긴 명령은 코드 안에서 가로 스크롤 |
| 페이지 목차 | 큰 화면은 오른쪽, 중간 화면은 본문 위 |
| 모바일 | 900px 이하에서 목차 서랍, 560px 이하에서 여백과 글자 크기 조정 |
| 터미널 | 어두운 창, 세 개의 창 버튼 모양, 실행 위치, 코드 복사 |
| AI 입력 | Codex, Kiro CLI, Claude Code 탭, 붙여넣을 위치, 같은 프롬프트 복사 |
| 상태 | “읽음” 기록, 핵심 과정만 계산하는 진행률, 이어 읽기 |
| 접근성 | 건너뛰기 링크, 키보드 초점, 모바일 Escape, live status, 동작 감소 |
| 오프라인 | 로컬 글꼴과 정적 HTML, 선택적 PWA 설치, 사용자 선택 업데이트 |

주 색상과 여백은 `assets/reader.css`의 CSS 변수에서 바꾼다. 완전히 다른 랜딩
페이지를 새로 만드는 대신 이 레이아웃을 해당 프로젝트의 교재에 적용한다.
글꼴 파일을 배포할 때 `OFL-NanumSquare.txt`도 함께 둔다.

화면을 바꿀 때 넣지 않는 디자인이 세 가지 있다. 상자, 인용문, 목차 항목의 한쪽 변에만
색 막대를 붙이지 않고(옆 강조 막대), 한쪽 변만 굵은 색 테두리인 카드를 만들지 않는다
(옆 탭 카드). 상자는 사방의 가는 테두리와 옅은 바탕으로 구분한다. 상태나 분류를 알약
모양 배지에 담지 않고 글자로 쓴다. `reader.css`의 인용문, JavaScript 안내, 현재 과정
표시가 이 기준을 따른다.

## 파일 구조

```text
workshop/
  course.json
  chapters/00-orientation.md
  prompts/00-orientation.md
  reference/facilitator.md
  assets/reader.css, reader.js, theme.js, reader-pwa.js
  assets/fonts/, icons/, mark.svg
  scripts/build.mjs, pwa.mjs, package_handbook.py
  tests/
  package.json, package-lock.json
  site/                       생성된 HTML
  .local/downloads/            ZIP과 SHA-256
```

빌더는 해당 `course.json` 옆의 `assets/`를 읽는다. 원본 프로젝트의 `public/`,
Node API, 배포 스크립트나 서비스 설정은 필요하지 않다.

## 과정 매니페스트

| 필드 | 조건 |
|---|---|
| `id` | 필수, 안정적인 소문자 영문, 숫자, 하이픈 slug. ZIP 최상위 폴더에 사용 |
| `title`, `subtitle` | 필수, 비어 있지 않은 과정 제목과 설명 |
| `brand`, `brandSubtitle` | 왼쪽 상단의 짧은 프로젝트 이름과 부제 |
| `eyebrow`, `intro` | 개요의 상단 라벨과 소개 문장. HTML 대신 일반 텍스트 |
| `terminalLabel` | 셸 블록의 공통 실행 위치. 각 명령의 세부 폴더는 본문에도 명시 |
| `language` | 문서 언어 태그, 기본 `ko`. 기본 리더의 조작 문구는 한국어 |
| `updatedAt` | 선택, `YYYY-MM-DD`. 실제 편집/검토일, 배포 성공 날짜가 아님 |
| `includePromptCards` | `true`이면 모든 장의 같은 slug 카드가 필요 |
| `chapters` | 필수, 비어 있지 않은 순서 있는 장 목록 |
| `references` | 필수, 빈 배열 가능 |
| `diagram` | 선택, `{asset: "flow.svg", title: "...", caption: "..."}` |

각 장은 `id`, `slug`, `title`, `day`, `minutes`와 선택적 `summary`를 가진다.
`id`는 `00`, `01`처럼 순서에 맞추고, `slug`는 안전한 소문자 영문, 숫자, 하이픈
이름이다. `minutes`는 양의 정수이며 `day`는 1 이상 오름차순이다.
장 소스는 `chapters/<slug>.md`, 참고 소스는 `reference/<slug>.md`다.

`coreChapterCount`, `bufferMinutes`, `targetMinutes`는 모두 지정하거나 모두 생략한다.
지정하면 앞의 핵심 장은 `day: 1`, 나머지 선택 장은 `day: 2`이며,
핵심 장 시간 합계 + 여유 시간 = 목표 시간이다. 마지막 핵심 장의 “다음”은
전체 과정으로 돌아간다. 생략하면 `day`별 다일 과정으로 표시한다.
실습 자원 정리가 핵심 완료에 필요하면 시간 예산에도 포함한다.

## Markdown과 카드

본문 첫 H1은 장 제목으로 사용한다. H2/H3는 페이지 목차가 된다.
Markdown 링크와 한국어 제목 anchor는 빌드 때 HTML에 맞게 바뀐다.
과정 밖 저장소 파일 링크는 읽기용 “소스 참고”로 표시하므로 중요한 실습
설명은 교재 안에 포함하거나 정확한 소스 위치를 본문에 적는다.

`ai-prompt` 코드 블록은 바로 AI 입력 화면으로 렌더링된다.
독립 카드 `prompts/<slug>.md`에는 하나의 `ai-prompt` 블록을 둔다.
빌더는 그 블록만 본문에 입력 카드로 덧붙이며 Markdown 다운로드도 제공한다.
카드 머리말, 도구 실행 명령과 자연어 프롬프트를 한 복사 영역에 섞지 않는다.

이미지는 `assets/`에 두고 상대 링크로 연결한다. 지원 자산 형식은
CSS, JS, SVG, PNG, ICO, WOFF/WOFF2, TXT다. 외부 이미지는 외부 출처 링크로
바뀌어 오프라인 페이지 로드가 외부 이미지 호스트에 의존하지 않는다.
개요 그림은 SVG 파일 이름으로 지정하며 이미지로 삽입한다.

## 캐시와 저장

리더의 URL 경로가 읽기 기록, 테마, AI 탭의 저장 공간을 나눈다. 진행률 키에는
과정 ID와 장 구성도 포함하므로 과정 구성이 바뀌면 읽기 기록이 새로 시작한다.
다른 탭의 읽기 기록 변경은 같은 과정에 반영한다.

서비스 워커는 교재 URL 범위에서 생성된 HTML과 허용된 정적 파일만 저장한다.
API, 다운로드 ZIP과 외부 요청은 가로채지 않는다. 새 버전 설치 실패 시
기존 캐시를 유지하며 업데이트 버튼을 누른 탭만 새로고침한다.
`file://`에서는 서비스 워커와 웹 매니페스트를 로드하지 않는다.
