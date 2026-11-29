<!--
작성용 장 템플릿. {{UPPER_SNAKE_CASE}}는 치환 필드이며 이 상태로 명령을 실행하지 않습니다.
필드 안내:
- CHAPTER_ID / CHAPTER_TITLE: 과정 안의 식별자와 행동 중심 제목.
- TRACK / ESTIMATED_TIME / PREREQUISITES: 핵심 또는 선택, 예상 시간, 시작 전에 확인할 결과.
- INTRODUCTION: 왜 이 작업을 하는지와 이번에 만들거나 확인할 결과를 두 문장 안팎으로 작성.
- OUTCOME / PASS_CRITERION / EVIDENCE: 관찰할 동작, 구체적인 통과 기준, 출력이나 파일 위치.
  예: 빈 입력 처리 / 지정한 입력 오류를 반환 / 테스트 이름과 실행 로그. 결과 행은 필요한 만큼 반복.
- RUN_HOST / SHELL_NAME / WORK_DIR: 실행할 장치, 셸, 참가자 작업 폴더의 절대 경로.
- INPUT_AND_SOURCE_NOTES: 읽을 파일과 입력 자료, 선행 결과, 자료의 출처나 한계.
- PRECHECK_COMMANDS / EXPECTED_PREFLIGHT: 준비 상태를 확인하는 실제 명령과 기대 출력.
- ACTION_TITLE / ACTION_PURPOSE / ACTION_COMMANDS / EXPECTED_CHANGE: 작업 이름, 이유, 명령, 예상 변화.
- AGENT_START_COMMAND / PROMPT_CARD_LINK: 해당 환경에서 확인한 코딩 도구 실행 명령과 카드 상대 경로.
- TASK_INTENT / CONTEXT_FILES / CHANGE_SCOPE / INVARIANTS / AGENT_TASK / EXECUTION_SCOPE:
  목적, 먼저 읽을 파일, 수정 범위, 유지할 조건, 요청할 작업, 이번에 요청한 실행 범위.
- CHECK_COMMANDS / EXPECTED_CHECK_RESULT / RESULTS_PATH: 실제 검사 명령, 통과할 출력, 참가자 결과 기록 경로.
- FAILURE_SYMPTOM / FIRST_CHECK / RECOVERY: 예상 증상, 첫 진단 위치나 명령, 범위 안에서 재개할 방법.
- CLEANUP_PLAN_COMMANDS / CLEANUP_EXECUTE_COMMANDS / CLEANUP_VERIFY_COMMANDS:
  원격 자원이 있는 경로에서만, 소유 대상 조회와 계획 / 요청한 정리 / 실제 삭제 후 조회 명령.
- NEXT_LINK / NEXT_LABEL: 다음 장, 핵심 종료 안내 또는 선택 과정 링크와 이름.
기본 셸 예시는 Bash입니다. 다른 셸을 지원하면 명령과 펜스 언어를 함께 바꿉니다.
프롬프트 안의 필드는 일반 텍스트로 채우고 코드 펜스를 중첩하지 않습니다.
선택 블록은 조건에 맞을 때만 남기고, 작성 메모는 참가자용 문서에서 제거합니다.
-->

# {{CHAPTER_ID}}. {{CHAPTER_TITLE}}

{{INTRODUCTION}}

| 구분 | 예상 시간 | 시작 조건 |
|---|---|---|
| {{TRACK}} | {{ESTIMATED_TIME}} | {{PREREQUISITES}} |

## 이번 장에서 확인할 결과

| 결과물 또는 동작 | 통과 기준 | 남길 증거 |
|---|---|---|
| {{OUTCOME}} | {{PASS_CRITERION}} | {{EVIDENCE}} |

## 1. 입력 자료와 작업 위치 확인

명령 실행 장치: **{{RUN_HOST}}**. 사용할 셸: **{{SHELL_NAME}}**.
작업 폴더는 `{{WORK_DIR}}`입니다.

{{INPUT_AND_SOURCE_NOTES}}

터미널에서 실행합니다.

```bash
cd "{{WORK_DIR}}"
pwd
{{PRECHECK_COMMANDS}}
```

확인할 출력: {{EXPECTED_PREFLIGHT}}

## 2. {{ACTION_TITLE}}

{{ACTION_PURPOSE}}

<!-- 이 작업에서 필요한 실행 방식만 남깁니다. 둘 다 사용하면 순서를 명시합니다. -->
### 터미널에서 실행

```bash
cd "{{WORK_DIR}}"
{{ACTION_COMMANDS}}
```

예상 변화: {{EXPECTED_CHANGE}}

<!-- 선택: 코딩 도구에 맡길 작업이 있는 경우에만 유지합니다. -->
### 코딩 도구에 요청

같은 작업 폴더에서 사용할 코딩 도구를 엽니다.

```bash
cd "{{WORK_DIR}}"
{{AGENT_START_COMMAND}}
```

다음 블록은 코딩 도구의 대화 입력창에 전달합니다. 연결된 [프롬프트 카드]({{PROMPT_CARD_LINK}})와 작업 범위, 완료 기준을 맞춥니다.

```ai-prompt
이번 작업의 목적:
{{TASK_INTENT}}

작업 폴더: {{WORK_DIR}}
먼저 읽을 파일: {{CONTEXT_FILES}}
수정 범위: {{CHANGE_SCOPE}}
유지할 조건: {{INVARIANTS}}
이번 실행 범위: {{EXECUTION_SCOPE}}

실제 파일과 입력 자료를 확인하고, 변경할 부분과 검사 방법을 짧게 설명한 뒤 진행해 주세요.
{{AGENT_TASK}}

완료 기준: {{PASS_CRITERION}}
검사 명령: {{CHECK_COMMANDS}}
변경 파일, 실제 실행한 검사와 결과, 남은 문제를 알려 주세요.
실행하지 않은 항목은 미실행으로 기록하세요.
```

<!-- 선택: 서버 등 장기 실행이 필요하면 터미널 A의 시작 명령, 준비 완료 표시와 종료 방법을
쓰고, 터미널 B에는 경로와 환경을 다시 설정하는 명령, 요청과 기대 응답을 별도 bash 펜스로 추가합니다. -->

## 3. 결과 확인과 기록

터미널에서 검사합니다.

```bash
cd "{{WORK_DIR}}"
{{CHECK_COMMANDS}}
```

통과할 출력 또는 동작: {{EXPECTED_CHECK_RESULT}}

`{{RESULTS_PATH}}`에 실행 시점, 소스와 도구 버전, 작업 위치, 명령과 종료 상태를 기록합니다. 아래 표에는 실제 결과를 채웁니다. 외부 호출이나 배포를 검사했다면 대상과 응답 완료 여부도 적습니다.

| 확인 항목 | 상태 | 실제 증거와 남은 문제 |
|---|---|---|
| {{OUTCOME}} | 미실행 | 실행 후 기록 |

상태는 통과, 실패, 미실행, 해당 없음 중 실제 결과에 맞게 적습니다. 교재의 읽음 표시는 이 검사를 대신하지 않습니다.

## 막혔을 때

| 증상 | 먼저 확인할 것 | 재개 방법 |
|---|---|---|
| {{FAILURE_SYMPTOM}} | {{FIRST_CHECK}} | {{RECOVERY}} |

실패한 명령, 관련 출력과 파일을 좁혀 확인합니다. 해결되지 않으면 마지막으로 확인한 단계와 다음 점검 위치를 결과 기록에 남깁니다.

<!-- 선택: 이 장 또는 이어받은 실습에서 원격 자원이 실제로 존재할 때만 아래 부분을 유지합니다.
기존 정리 안내가 있다면 그 안내로 연결할 수 있습니다. 로컬 전용 과정에서는 이 부분을 제거합니다. -->
## 자원 정리 또는 인계

먼저 실제 자원 식별자와 소유 범위를 조회하고 계획을 확인합니다. 공유 자원과 유지할 자원을 구분합니다.

```bash
cd "{{WORK_DIR}}"
{{CLEANUP_PLAN_COMMANDS}}
```

참가자가 정리하기로 한 소유 자원에 대해 실행합니다.

```bash
cd "{{WORK_DIR}}"
{{CLEANUP_EXECUTE_COMMANDS}}
```

삭제 후 상태를 다시 조회합니다.

```bash
cd "{{WORK_DIR}}"
{{CLEANUP_VERIFY_COMMANDS}}
```

| 소유 자원 식별자 | 삭제 또는 유지 결정 | 실제 상태와 조회 시각 | 남은 조치, 담당자, 확인 시점 |
|---|---|---|---|
| 참가자가 조회해 기록 | 참가자가 결정해 기록 | 아직 확인하지 않음 | 결과에 따라 기록 |

로컬 파일 삭제와 원격 삭제 결과를 각각 확인합니다. 남은 로그나 아티팩트, 진행 중인 작업도 기록하고 정리를 마치지 못했다면 담당자에게 인계합니다.

다음 단계: [{{NEXT_LABEL}}]({{NEXT_LINK}})
