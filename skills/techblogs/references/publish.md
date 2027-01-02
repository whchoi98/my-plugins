# 블로그 저장소에 올리기

대상은 `whchoi98.github.io` 저장소(Jekyll, GitHub Pages)다. 저장소의 `CLAUDE.md`와 `docs/CLAUDE.md`가 이 문서보다 우선한다. 두 문서가 다르면 저장소 쪽을 따르고 차이를 사용자에게 알린다.

## 게시물 한 편의 파일

```
docs/techblog/<분류 폴더>/
  <slug>.md               front matter만 있는 파일 (layout: report, rail: true)
  <slug>-report.html      한영 리포트 페이지. report 레이아웃이 iframe으로 넣는다
  <slug>-assets/          리포트가 가리키는 그림
```

- `<slug>.md`에는 본문을 쓰지 않는다. `report_src`가 리포트 주소를 가리킨다.
- `rail: true`는 레이아웃이 따라오는 목차를 그리게 하는 값이다 (2027-01-02 확정). `build_post.py`가 쓴다. 저장소의 `_layouts/report.html`에 `page.rail` 부분이 없으면 `place_post.py`가 아무것도 복사하지 않고 멈춘다. 레이아웃을 먼저 올린 뒤 배치한다([design-spec.md](design-spec.md)의 "블로그 레이아웃과 맞물리는 부분").
- 분류는 `_config.yml`의 `blog_categories`에 있는 이름만 쓴다. 새 분류는 폴더, `index.md`, `_config.yml` 등록, 아이콘이 함께 필요하므로 사용자에게 먼저 묻는다.
- 목록(홈, 분류, 태그)은 `date` 최신순으로 5개씩 보인다. 옮겨 싣는 글은 원문 게시일을 `date`로 쓴다.

## 리뷰 화면

초안을 빌드하고 검사한 뒤 사용자에게 리뷰를 요청하기 전에 리뷰 화면을 열고 주소를 준다(2026-12-05 확정). 사용자는 다른 기기의 브라우저에서 code-server의 포트 proxy로 연다.

```bash
python3 "${CLAUDE_SKILL_DIR}/scripts/review_post.py" "$W" --blog <블로그 저장소> --serve    # 백그라운드로 실행
python3 "${CLAUDE_SKILL_DIR}/scripts/review_post.py" "$W" --blog <블로그 저장소>            # 고친 뒤에 다시
```

1. 처음 실행하면 `$W/review/index.html`에 지금 빌드한 페이지 하나를 보여 주는 화면이 생기고 그 버전이 `review/versions/01/`에 보존된다.
2. 글을 고쳐 다시 빌드한 뒤 실행하면 마지막으로 보존한 버전이 왼쪽, 고친 버전이 오른쪽에 나란히 놓이고 고친 버전이 다음 번호로 보존된다. 페이지가 같으면 화면만 다시 만든다.
3. 보존한 버전이 없고 `--blog`의 저장소에 같은 slug의 글이 있으면 게시본이 왼쪽에 놓인다. 이미 올린 글을 고칠 때의 첫 화면이다.
4. 양쪽 머리에 읽는 시간, 챕터 수, 본문 층의 표와 코드 상자의 수, 접는 상자의 수가 적힌다.

- `--serve`는 `$W/review`를 `127.0.0.1`에만 열고 로컬 주소(`http://127.0.0.1:<포트>/index.html`)와 proxy 경로(`<code-server 주소>/proxy/<포트>/index.html`)를 출력한다. 기본 포트는 4191이고 사용 중이면 다음 빈 포트를 골라 알려 준다. 두 주소를 사용자에게 그대로 전한다.
- 명령은 끝나지 않고 서버로 남으므로 Claude Code에서는 백그라운드 Bash로 실행한다. 서버가 실행 중인 동안 다시 실행하면 화면만 바뀌고 같은 주소가 출력된다.
- 리뷰가 끝나면 출력된 PID로 서버를 내린다(`kill <PID>`). `pkill -f`로 이름을 찾아 내리지 않고 code-server를 다시 시작하지 않는다.
- 화면의 링크는 모두 상대 경로이고 복사한 페이지의 글꼴 주소도 상대 경로로 바뀌므로 proxy 경로 뒤에서도 열린다. `--blog`를 주면 그 저장소의 `assets`를 링크해 글꼴을 불러온다. 주지 않으면 글꼴이 설치되지 않은 브라우저에서 대체 글꼴로 보인다.
- `review/`는 작업 폴더에만 있다. 블로그 저장소에는 아무것도 쓰지 않고 배치 대상도 아니다.

## 배치와 빌드

최종 검수(SKILL.md 6단계)를 통과한 페이지만 배치한다 (2026-12-31 확정). `place_post.py`가 작업 폴더의 `final-review/`를 읽고, 검수 기록이 없거나 차단 지적이 남았거나 검수한 뒤에 글이 바뀌었으면 아무것도 복사하지 않고 멈춘다. `--no-review`는 사용자가 최종 검수를 빼라고 한 때에만 붙인다.

```bash
python3 "${CLAUDE_SKILL_DIR}/scripts/place_post.py" "$W/out" <블로그 저장소> --build
```

1. 같은 slug의 글이 있으면 멈춘다. 고친 글을 다시 올릴 때만 `--replace`를 붙인다.
2. 배치한 파일에 `check_post.py --blog`를 다시 실행한다(분류, 아이콘, `report_src` 확인). 새 글이면 최근 글 세 편과 나란히 놓은 `INFO` 줄과 같은 날 게시한 글이 있다는 `WARN`도 여기서 나온다.
3. `--build`는 블로그 저장소에 `scripts/build-lab-zip.sh`가 있으면 먼저 실행하고, `~/.local/share/gem/ruby/*/bin`을 PATH에 더한 뒤 `bundle exec jekyll build -d _site`를 실행한다. 그 다음 글 페이지와 리포트가 `_site`에 생겼는지 본다. Bundler와 Jekyll은 블로그 저장소의 README대로 설치한다(이 플러그인의 setup은 설치하지 않는다).
4. 마지막에 `git add <파일>` 줄을 파일마다 출력한다. 스크립트는 git을 실행하지 않는다.

배치 뒤 검사나 빌드가 실패해도 복사한 파일은 남는다. 작업 폴더에서 고쳐 다시 빌드한 뒤 `--replace`로 배치한다.

## 눈으로 확인

빌드한 사이트를 로컬 서버에서 열어 글꼴까지 불러온 화면을 캡처한다.

```bash
(cd <블로그 저장소>/_site && python3 -m http.server 4173 >/dev/null 2>&1 &)
uv run --no-project --with playwright==1.64.1 python "${CLAUDE_SKILL_DIR}/scripts/preview.py" \
  "http://localhost:4173/docs/techblog/<분류 폴더>/<slug>-report.html" --out-dir "$W/out/preview"
uv run --no-project --with playwright==1.64.1 python "${CLAUDE_SKILL_DIR}/scripts/preview.py" \
  "http://localhost:4173/docs/techblog/<분류 폴더>/<slug>/" --out-dir "$W/out/preview-embedded" --embedded
```

PNG를 Read 도구로 열어 본다. 이 캡처는 Claude가 화면을 직접 확인하는 용도이고 사용자의 리뷰는 위의 리뷰 화면으로 받는다. 확인할 것은 다음과 같다.

- 글꼴 줄에 `NanumSquareOTF_ac`와 `D2Coding`이 보이는가(없으면 대체 글꼴로 그려진 것이다)
- 두 언어에서 같은 자리에 같은 요소가 있는가
- 다크에서 표 머리, 코드 상자, 알약의 글자가 읽히는가
- 휴대폰 폭에서 페이지가 옆으로 밀리지 않고 넓은 그림만 상자 안에서 밀리는가
- 임베드 화면에서 리포트의 상단 막대가 숨겨지고 높이가 본문에 맞는가
- 임베드 화면에서 스크롤하면 오른쪽 목차(휴대폰 폭에서는 위쪽 줄)가 따라오고 지금 읽는 챕터가 표시되는가. 목차의 링크를 누르면 그 챕터로 가는가
- 이어서 읽을 글의 링크가 블로그 화면 전체에서 열리는가
- 접는 상자가 닫힌 상태로 보이고 제목만으로 안에 든 것을 알 수 있는가

끝나면 로컬 서버를 내린다. Playwright나 Chromium이 없으면 `my-plugins:setup`을 불러 설치한다.

## git

- `git add -A`를 쓰지 않는다. `place_post.py`가 출력한 파일을 하나씩 스테이징한다.
- 커밋 메시지는 Conventional Commits(`docs:`, `feat:`, `fix:`)다. 저장소의 기존 메시지 언어를 따른다.
- **main에 push하면 곧 배포다.** 커밋과 push는 사용자가 하라고 한 때에만 한다. push 전에 빌드 결과와 올라갈 파일 목록을 보여 준다.
- 커밋하기 전에 `final_review.py "$W"`를 한 번 더 실행한다. 종료 코드가 0이 아니면 커밋하지 않는다. 검수 통과는 발행 승인이 아니므로 사용자의 말을 따로 기다린다.
- 배포 뒤에는 글 주소(`https://whchoi98.github.io/docs/techblog/<분류 폴더>/<slug>/`)가 200으로 응답하는지 확인하고 알린다.

## 글을 내리거나 지울 때

게시물을 지우면 그 주소가 404가 된다. 지우는 범위(md, 리포트, 그림 폴더)와 시점은 사용자가 정한다. `git rm`도 파일을 하나씩 지정한다.

## 공개 전 확인

- 발행 간격을 독자가 따라 읽을 수 있는 속도로 유지한다. 하루에 여러 편을 올리지 않는다. 같은 날 게시한 글이 있다는 `WARN`이 나오면 사용자에게 알리고 게시일(`meta.json`의 `date`)을 정하게 한다. 연재도 편마다 날을 나눈다.
- 게시 전에 최근 글 세 편과 나란히 놓고 본다. `check_post.py --blog`의 `INFO` 줄에서 도입 문장, 챕터 순서, 그림 구성이 같으면 배치하기 전에 다시 쓴다(writing-rules.md의 "발행과 운영").
- 계정 ID, 내부 주소, 고객 이름, 시크릿이 본문, 코드, 그림에 없는가. 사내 자료에서 가져온 내용은 공개 문서로 확인되는 것만 싣는다.
- 다른 곳에 먼저 게시한 글이면 `origin`으로 원문을 밝혔는가. 전문을 다시 싣는 것이 원래 게시처의 기준에 맞는지는 사용자가 판단한다.
