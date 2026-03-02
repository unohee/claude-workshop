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
