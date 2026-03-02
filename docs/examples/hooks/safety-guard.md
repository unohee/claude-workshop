---
title: "safety-guard.sh — 위험 명령 차단 Hook"
---

# safety-guard.sh

위험한 Bash 명령을 사전에 차단하는 `PreToolUse` Hook입니다.

- **이벤트**: `PreToolUse` (도구 실행 전)
- **위치**: `~/.claude/hooks/safety-guard.sh`
- **의존성**: `jq`
- **관련 세션**: [3강: Hook 설정](../../sessions/03-hooks.md)

```bash title="safety-guard.sh"
#!/bin/bash
# Hook: PreToolUse — 위험한 Bash 명령을 사전 차단
# 위치: ~/.claude/hooks/safety-guard.sh
# 등록: settings.json → hooks.PreToolUse
# 의존성: jq

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')

# Bash 도구가 아니면 통과
if [ "$TOOL_NAME" != "Bash" ]; then
  echo '{"result": "continue"}'
  exit 0
fi

COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

# 위험 패턴 목록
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

echo '{"result": "continue"}'
```

## 차단 대상 명령

| 패턴 | 위험 유형 |
|------|-----------|
| `rm -rf /`, `rm -rf ~`, `rm -rf *` | 파일 시스템 삭제 |
| `git push.*--force` | 원격 저장소 덮어쓰기 |
| `git reset --hard` | 로컬 변경사항 손실 |
| `DROP TABLE`, `DROP DATABASE` | 데이터베이스 삭제 |
| `chmod 777` | 보안 취약 권한 |
| `> /dev/sda`, `mkfs`, `dd if=` | 디스크 파괴 |

## 사용법

1. `jq` 설치: `sudo apt install jq` (Ubuntu) / `brew install jq` (macOS)
2. 위 스크립트를 `~/.claude/hooks/safety-guard.sh`로 저장
3. 실행 권한 부여: `chmod +x ~/.claude/hooks/safety-guard.sh`
4. `settings.json`에 등록:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "type": "command",
        "command": "bash ~/.claude/hooks/safety-guard.sh"
      }
    ]
  }
}
```
