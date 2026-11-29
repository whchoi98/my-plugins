# 01. 환경과 작업 폴더 확인

## 학습 목표

현재 터미널의 작업 위치와 도구 버전을 확인하고 교재를 빌드합니다.

## 시작 상태

터미널에서 이 교재의 `package.json`과 `course.json`이 있는 폴더를 엽니다.
Node 24.18.1 이상(24 계열), npm, Python 3.10 이상이 필요합니다.
의존성의 첫 설치에는 npm 레지스트리 연결이 필요합니다.

## 실행

교재 폴더의 터미널에서 실행합니다.

```bash
pwd
node --version
npm --version
python3 --version
```

같은 폴더에서 의존성을 설치하고 HTML을 만듭니다.

```bash
npm ci
npm run build
```

## 확인

아래 명령이 `교재 준비 완료`를 출력해야 합니다.

```bash
node --input-type=module - <<'JS'
import { access } from 'node:fs/promises';
await access('site/index.html');
console.log('교재 준비 완료');
JS
```

## 막혔을 때

`package.json`을 찾지 못하면 `pwd`로 작업 폴더를 확인합니다. 네트워크 연결 때문에
설치가 실패하면 설치 성공으로 기록하지 않고 오류와 도구 버전을 진행자에게 전달합니다.

[작은 도구 구현](02-hands-on.md)으로 이어갑니다.
