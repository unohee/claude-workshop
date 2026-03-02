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
