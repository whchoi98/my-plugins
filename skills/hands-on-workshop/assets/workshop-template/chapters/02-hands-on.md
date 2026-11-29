# 02. 작은 도구를 구현하고 실행

## 학습 목표

함수의 입력과 출력을 먼저 정하고 실행 결과로 동작을 설명합니다.

## 시작 상태

이 예제는 파일을 수정하지 않고 Node에서 코드를 바로 실행합니다.
입력은 문자열 배열입니다. 공백을 제거하고 빈 문자열을 건너뛴 뒤,
처음 나타난 순서를 유지하며 중복을 제거합니다.

## 실행

교재 폴더의 터미널에서 실행합니다.

```bash
node --input-type=module - <<'JS'
const compactNames = values => [...new Set(values.map(value => value.trim()).filter(Boolean))];
console.log(compactNames(['  준비 ', '구현', '', '준비', ' 검증 ']));
JS
```

예상 출력입니다.

```text
[ '준비', '구현', '검증' ]
```

## AI와 함께 살펴보기

아래 블록은 선택한 AI CLI의 대화 입력창에 붙여넣습니다.

```ai-prompt
다음 함수의 입력과 출력 관계를 설명해줘.

const compactNames = values => [...new Set(values.map(value => value.trim()).filter(Boolean))];

문자열 배열만 받는 현재 입력 조건을 유지해줘.
빈 배열, 공백만 있는 문자열, 반복된 값의 결과를 각각 보여줘.
현재 코드를 실행하지 않았다면 예상 결과라고 표시해줘.
```

## 확인

세 가지 경계 입력을 터미널에서 직접 확인합니다.

```bash
node --input-type=module - <<'JS'
import assert from 'node:assert/strict';
const compactNames = values => [...new Set(values.map(value => value.trim()).filter(Boolean))];
assert.deepEqual(compactNames([]), []);
assert.deepEqual(compactNames([' ', '\t']), []);
assert.deepEqual(compactNames([' 나 ', '다', '나']), ['나', '다']);
console.log('세 가지 입력 확인 완료');
JS
```

## 막혔을 때

AI가 입력 조건을 바꾸거나 새로운 의존성을 추가했다면 변경 이유를 확인합니다.
예상 출력과 실제 출력이 다르면 입력 배열과 오류 원문을 함께 기록합니다.

[결과 확인과 마무리](03-validation.md)로 이동합니다.
