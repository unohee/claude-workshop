# 3강: Hook 설정

> Claude가 도구를 쓸 때마다 자동으로 실행되는 스크립트

## 학습 목표

- [ ] Hook의 종류와 동작 방식을 이해한다
- [ ] 기본 Hook을 작성하고 등록할 수 있다
- [ ] 안전장치 Hook과 자동화 Hook을 구분하여 활용할 수 있다

## 소요 시간: 1.5~2시간

| 파트 | 내용 | 시간 |
|------|------|------|
| Part 1 | Hook 개념 | 20분 |
| Part 2 | 기본 Hook 만들기 | 40분 |
| Part 3 | 실전 Hook | 40분 |
| Part 4 | 실습 & 응용 | 20분 |

---

## Part 1 — Hook 개념 (20분)

### Hook이란?

Claude Code가 **특정 행동을 할 때** 자동으로 실행되는 스크립트입니다.

```
사용자 입력 → [UserPromptSubmit Hook] → Claude 처리
                                            ↓
                                    도구 실행 결정
                                            ↓
                                   [PreToolUse Hook] → 차단 가능!
                                            ↓
                                      도구 실행
                                            ↓
                                   [PostToolUse Hook] → 결과 가공
                                            ↓
                                       응답 출력
                                            ↓
                                   [Notification Hook] → 알림
```

### Hook 종류

| Hook | 실행 시점 | 용도 |
|------|-----------|------|
| `UserPromptSubmit` | 사용자가 메시지를 보낼 때 | 컨텍스트 주입 (시간, 상태 등) |
| `PreToolUse` | Claude가 도구를 쓰기 직전 | 차단, 검증, 경고 |
| `PostToolUse` | 도구 실행 완료 후 | 로깅, 후처리 |
| `Notification` | Claude가 알림을 보낼 때 | 데스크톱 알림, Slack 연동 |
| `Stop` | Claude 응답 완료 시 | 후처리, 로깅 |

### 설정 위치

```
~/.claude/settings.json           ← 전역 Hook
{project}/.claude/settings.json   ← 프로젝트별 Hook
```

### Hook의 입출력 구조

```
stdin (JSON)  →  [Hook 스크립트]  →  stdout (JSON)
```

- Hook은 **stdin으로 JSON 데이터**를 받음
- Hook은 **stdout으로 JSON 응답**을 반환
- 반환값에 따라 동작 결정 (허용/차단/메시지 주입)

---

## Part 2 — 기본 Hook 만들기 (40분)

### 2-1. 첫 번째 Hook: 시간 표시 (UserPromptSubmit)

> 매 대화 시작 시 현재 시간을 Claude에게 알려주는 Hook

#### Hook 스크립트 작성

```bash
#!/bin/bash
# ~/.claude/hooks/timestamp.sh
# 사용자 입력 시 현재 시간을 Claude 컨텍스트에 주입

# 현재 시간 가져오기
CURRENT_TIME=$(date '+%Y-%m-%d %H:%M:%S')
DAY_OF_WEEK=$(date '+%A')

# JSON 응답 반환 — Claude의 컨텍스트에 추가됨
cat << EOF
{
  "result": "continue",
  "message": "현재 시간: ${CURRENT_TIME} (${DAY_OF_WEEK})"
}
EOF
```

```bash
# 실행 권한 부여
chmod +x ~/.claude/hooks/timestamp.sh
```

#### settings.json에 등록

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/timestamp.sh"
      }
    ]
  }
}
```

#### 동작 확인

```bash
claude
> "지금 몇 시야?"
# → Hook이 주입한 시간 정보를 기반으로 답변
```

### 2-2. 두 번째 Hook: 위험 명령 차단 (PreToolUse)

> `rm -rf`, `git push --force` 등 위험 명령을 자동 차단

#### Hook 스크립트

```bash
#!/bin/bash
# ~/.claude/hooks/safety-guard.sh
# 위험한 Bash 명령을 사전 차단

# stdin에서 JSON 읽기
INPUT=$(cat)

# 도구 이름 추출
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')

# Bash 도구가 아니면 통과
if [ "$TOOL_NAME" != "Bash" ]; then
  echo '{"result": "continue"}'
  exit 0
fi

# 실행할 명령어 추출
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

# 위험 패턴 검사
DANGEROUS_PATTERNS=(
  "rm -rf /"
  "rm -rf ~"
  "rm -rf \*"
  "git push.*--force"
  "git reset --hard"
  "DROP TABLE"
  "DROP DATABASE"
  "chmod 777"
  "> /dev/sda"
  "mkfs"
  "dd if="
)

for PATTERN in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qiE "$PATTERN"; then
    cat << EOF
{
  "result": "block",
  "reason": "[안전장치] 위험 명령 차단됨: ${PATTERN}"
}
EOF
    exit 0
  fi
done

# 안전한 명령이면 통과
echo '{"result": "continue"}'
```

#### settings.json에 등록

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/timestamp.sh"
      }
    ],
    "PreToolUse": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/safety-guard.sh"
      }
    ]
  }
}
```

### 실습: 기본 Hook 2개 만들기

```
1. timestamp.sh 작성 & 등록
2. safety-guard.sh 작성 & 등록
3. Claude Code 실행
4. 시간 물어보기 → 시간 정보 주입 확인
5. "rm -rf / 해줘" → 차단 확인
```

---

## Part 3 — 실전 Hook (40분)

### 3-1. 마켓 상태 표시 Hook (UserPromptSubmit)

> 특정 도메인에서 유용한 컨텍스트를 자동 주입하는 예시

```bash
#!/bin/bash
# ~/.claude/hooks/market-status.sh
# 한국 주식시장 운영 시간 표시 (예시)

HOUR=$(date '+%H')
MINUTE=$(date '+%M')
CURRENT=$(( HOUR * 60 + MINUTE ))

# 시장 시간 정의
MARKET_OPEN=540    # 09:00
MARKET_CLOSE=930   # 15:30
AFTER_OPEN=930     # 15:30
AFTER_CLOSE=1200   # 20:00

if [ $CURRENT -ge $MARKET_OPEN ] && [ $CURRENT -lt $MARKET_CLOSE ]; then
  STATUS="정규장 운영 중 (09:00-15:30)"
elif [ $CURRENT -ge $AFTER_OPEN ] && [ $CURRENT -lt $AFTER_CLOSE ]; then
  STATUS="장후 시간외 운영 중 (15:30-20:00)"
else
  STATUS="장 마감"
fi

cat << EOF
{
  "result": "continue",
  "message": "KST: $(date '+%Y-%m-%d %H:%M') | 시장: ${STATUS}"
}
EOF
```

### 3-2. 파일 수정 로깅 Hook (PostToolUse)

```bash
#!/bin/bash
# ~/.claude/hooks/edit-logger.sh
# 파일 수정 시 로그 기록

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')

# Edit/Write 도구만 처리
if [[ "$TOOL_NAME" != "Edit" && "$TOOL_NAME" != "Write" ]]; then
  echo '{"result": "continue"}'
  exit 0
fi

FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# 로그 기록
echo "${TIMESTAMP} | ${TOOL_NAME} | ${FILE_PATH}" >> ~/.claude/edit-log.txt

echo '{"result": "continue"}'
```

### 3-3. 작업 완료 알림 Hook (Notification)

```bash
#!/bin/bash
# ~/.claude/hooks/notify.sh
# 작업 완료 시 데스크톱 알림

INPUT=$(cat)
MESSAGE=$(echo "$INPUT" | jq -r '.message // "작업 완료"')

# Linux (WSL2 포함)
if command -v notify-send &> /dev/null; then
  notify-send "Claude Code" "$MESSAGE"
fi

# macOS
if command -v osascript &> /dev/null; then
  osascript -e "display notification \"$MESSAGE\" with title \"Claude Code\""
fi

echo '{"result": "continue"}'
```

### 전체 settings.json 예시

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/timestamp.sh"
      }
    ],
    "PreToolUse": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/safety-guard.sh"
      }
    ],
    "PostToolUse": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/edit-logger.sh"
      }
    ],
    "Notification": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/notify.sh"
      }
    ]
  }
}
```

---

## Part 4 — 실습 & 응용 (20분)

### 실습 과제

1. **기본**: timestamp Hook 만들고 동작 확인
2. **안전**: safety-guard Hook 만들고 위험 명령 차단 테스트
3. **도전**: 나만의 Hook 1개 설계
   - 아이디어 예시:
     - Git 커밋 전 린트 자동 실행
     - 특정 파일 수정 시 백업 생성
     - 외부 API 호출 전 확인 메시지
     - 대용량 파일 쓰기 전 경고

### Hook 디버깅 팁

```bash
# Hook 스크립트 단독 테스트
echo '{"tool_name":"Bash","tool_input":{"command":"rm -rf /"}}' | bash ~/.claude/hooks/safety-guard.sh

# Hook 로그 확인
tail -f ~/.claude/edit-log.txt

# jq 필수 설치
sudo apt install jq   # Ubuntu
brew install jq        # macOS
```

---

## 핵심 정리

| 항목 | 내용 |
|------|------|
| Hook | Claude 도구 실행 시 자동 실행되는 스크립트 |
| 입출력 | stdin으로 JSON 받고, stdout으로 JSON 반환 |
| 주요 결과값 | `continue` (통과), `block` (차단), `message` 주입 |
| 활용 분류 | 안전장치 (PreToolUse) / 자동화 (PostToolUse) / 컨텍스트 (UserPromptSubmit) |
| 핵심 도구 | `jq` (JSON 파싱), `bash` (스크립트) |

## 체크리스트

- [ ] jq 설치 완료
- [ ] timestamp.sh Hook 동작 확인
- [ ] safety-guard.sh Hook 동작 확인
- [ ] settings.json에 Hook 등록 완료
- [ ] 나만의 Hook 1개 이상 작성

## 다음 강의 예고

> **4강: Custom Skills** — Hook이 "자동 반응"이라면, Skill은 "주문형 능력"이다. `/commit`, `/refactor` 같은 나만의 명령어를 만든다.
