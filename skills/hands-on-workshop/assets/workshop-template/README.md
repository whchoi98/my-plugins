# 워크숍 리더

이 폴더는 `hands-on-workshop` 스킬이 준비한 독립 실행 교재입니다. 포함된 과정은 리더를
확인하기 위한 예제입니다. 실제 프로젝트의 목표, 실행 명령, 완료 기준으로
`course.json`, `chapters/`, `prompts/`, `reference/`를 바꿔 사용합니다.

## 실행

이 폴더에서 Node 24.18.1 이상(24 계열), npm과 Python 3.10 이상을 사용합니다.
`.nvmrc`는 검증에 사용한 Node 버전을 지정합니다.

```bash
npm ci
npm run check
npm run build
python3 -m http.server 8080 --bind 127.0.0.1 --directory site
```

브라우저에서 `http://localhost:8080`을 엽니다. 서버 명령은 실행 상태를 유지하며,
끝낼 때 `Ctrl+C`를 누릅니다. `site/index.html`을 파일로 직접 열어도 읽을 수 있습니다.
HTML과 글꼴은 모두 로컬 자산입니다.

## 교재 만들기

`course.json`에 등록한 문서만 빌드합니다. 장 번호는 `00`부터 순서대로,
`slug`는 해당 Markdown 파일 이름과 일치시킵니다. `includePromptCards: true`이면
모든 장에 같은 이름의 `prompts/<slug>.md`가 필요합니다.

터미널 명령은 `bash` 또는 `sh`, AI 입력은 `ai-prompt`, 파일 내용은 해당 언어로
코드 블록을 표시합니다. 명령을 실행할 폴더는 명령 앞의 문장에 적습니다.
본문의 상대 Markdown 링크는 HTML 링크로 바뀌며, 없는 문서나 제목 링크는 빌드에서
실패합니다.

`coreChapterCount`, `bufferMinutes`, `targetMinutes`를 함께 지정하면 본 실습과
심화 선택을 구분합니다. 본 실습은 `day: 1`, 이후 선택 장은 `day: 2`이며,
본 실습 시간 합계와 여유 시간의 합은 목표 시간과 같아야 합니다.
세 필드를 모두 생략하면 `day`별 일반 다일 과정으로 표시합니다.

`brand`, `brandSubtitle`, `eyebrow`, `intro`, `terminalLabel`은 표시 문구입니다.
`diagram`은 `assets/`의 SVG 이름과 `title`, `caption`을 받습니다.
그림이 필요 없으면 `diagram`을 생략합니다. 나눔스퀘어 글꼴과 라이선스는
`assets/fonts/`에 함께 보관합니다.

## 오프라인 ZIP

```bash
npm run package
```

`site/`를 새로 빌드하고 `.local/downloads/handbook.zip`과 `.sha256`을 만듭니다.
ZIP을 모두 풀고 과정 ID 폴더 안의 `index.html`을 엽니다. 실습용 소스와 도구는
교재와 별도로 준비합니다.

`site/`는 생성기가 관리하는 출력 폴더입니다. 다른 파일을 보관하지 않습니다.
다운로드 ZIP과 배포 상태, 계정 설정은 이 폴더 밖에 둡니다.

HTTPS 또는 localhost에서는 교재 범위의 서비스 워커가 페이지를 미리 저장합니다.
업데이트는 읽는 사람이 버튼을 누를 때 적용합니다. `file://`에서는 서비스 워커를
등록하지 않습니다. 상위 앱에 넣을 때는 상위 앱의 캐시에서 워크숍 경로를 제외합니다.

## 브라우저 검사

Playwright와 Chromium이 준비된 환경에서 실행합니다.

```bash
WORKSHOP_BROWSER_TEST=1 npm run check
```

모듈이나 브라우저가 별도 위치에 있으면 `PLAYWRIGHT_MODULE`에 Playwright의
`index.mjs` 절대 경로, `CHROME_EXECUTABLE`에 Chromium 실행 파일의 절대 경로를
지정합니다. 기본 검사는 브라우저 검사를 건너뛰고 그 상태를 출력합니다.

로컬 빌드, 교재 패키징, 브라우저 검사는 수업의 실제 배포나 모델 호출을 증명하지
않습니다. 진행자 리허설은 대상 프로젝트에서 따로 수행하고 관찰 결과를 기록합니다.
