---
title: "settings-example.json — 통합 설정 예제"
---

# settings-example.json

Hook과 MCP 서버를 포함한 Claude Code 통합 설정 예제입니다.

- **위치**: `~/.claude/settings.json`
- **관련 세션**: [5강: MCP 서버 연동](../../sessions/05-mcp-servers.md)

```json title="settings-example.json"
{
  "permissions": {
    "allow": [
      "Read",
      "Glob",
      "Grep",
      "Write",
      "Edit"
    ],
    "deny": [
      "Bash(rm -rf *)",
      "Bash(rm -rf /)",
      "Bash(git push --force)",
      "Bash(git reset --hard)",
      "Bash(DROP TABLE)",
      "Bash(chmod 777)"
    ]
  },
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
  },
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@anthropic-ai/mcp-playwright@latest"]
    }
  }
}
```

## 구성 요소

### permissions
- **allow**: 자동 승인할 도구 목록
- **deny**: 차단할 위험 명령 패턴

### hooks
- **UserPromptSubmit**: 프롬프트 제출 시 시간 주입 ([timestamp.sh](../hooks/timestamp.md))
- **PreToolUse**: 도구 실행 전 위험 명령 차단 ([safety-guard.sh](../hooks/safety-guard.md))

### mcpServers
- **playwright**: 브라우저 자동화 MCP 서버
