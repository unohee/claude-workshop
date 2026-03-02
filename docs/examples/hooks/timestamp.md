---
title: "timestamp.sh — 시간 주입 Hook"
---

# timestamp.sh

현재 시간을 Claude 컨텍스트에 자동 주입하는 `UserPromptSubmit` Hook입니다.

- **이벤트**: `UserPromptSubmit` (프롬프트 제출 시)
- **위치**: `~/.claude/hooks/timestamp.sh`
- **관련 세션**: [3강: Hook 설정](../../sessions/03-hooks.md)

```bash title="timestamp.sh"
#!/bin/bash
# Hook: UserPromptSubmit — 현재 시간을 Claude 컨텍스트에 주입
# 위치: ~/.claude/hooks/timestamp.sh
# 등록: settings.json → hooks.UserPromptSubmit

CURRENT_TIME=$(date '+%Y-%m-%d %H:%M:%S')
DAY_OF_WEEK=$(date '+%A')

cat << EOF
{
  "result": "continue",
  "message": "현재 시간: ${CURRENT_TIME} (${DAY_OF_WEEK})"
}
EOF
```

## 사용법

1. 위 스크립트를 `~/.claude/hooks/timestamp.sh`로 저장
2. 실행 권한 부여: `chmod +x ~/.claude/hooks/timestamp.sh`
3. `settings.json`에 등록:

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
