---
title: 예제 코드
description: 워크샵에서 사용하는 예제 설정 파일 모음
---

# 예제 코드

워크샵에서 사용하는 예제 설정 파일 모음입니다.
각 예제는 해당 세션에서 직접 활용합니다.

## CLAUDE.md 예제

| 파일 | 설명 | 관련 세션 |
|------|------|-----------|
| [minimal.md](claude-md/minimal.md) | 최소 설정 (3줄) | [2강: CLAUDE.md 작성](../sessions/02-claude-md.md) |
| [standard.md](claude-md/standard.md) | 표준 설정 (언어, 스택, 규칙, Git) | [2강: CLAUDE.md 작성](../sessions/02-claude-md.md) |

## Hook 스크립트

| 파일 | 설명 | 관련 세션 |
|------|------|-----------|
| [timestamp.sh](hooks/timestamp.md) | 현재 시간 컨텍스트 주입 (UserPromptSubmit) | [3강: Hook 설정](../sessions/03-hooks.md) |
| [safety-guard.sh](hooks/safety-guard.md) | 위험 명령 사전 차단 (PreToolUse) | [3강: Hook 설정](../sessions/03-hooks.md) |

## Custom Skill 예제

| 파일 | 설명 | 관련 세션 |
|------|------|-----------|
| [commit.md](skills/commit.md) | Git 커밋 자동화 스킬 | [4강: Custom Skills](../sessions/04-custom-skills.md) |
| [status.md](skills/status.md) | 프로젝트 상태 점검 스킬 | [4강: Custom Skills](../sessions/04-custom-skills.md) |

## MCP 서버 설정

| 파일 | 설명 | 관련 세션 |
|------|------|-----------|
| [settings-example.json](mcp/settings-example.md) | Hook + MCP 통합 설정 예제 | [5강: MCP 서버 연동](../sessions/05-mcp-servers.md) |
