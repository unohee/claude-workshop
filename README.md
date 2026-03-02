# Claude Code Workshop

> Claude Code CLI를 활용한 AI-Assisted Development 워크샵

## 워크샵 개요

| 항목 | 내용 |
|------|------|
| **대상** | Claude Code를 처음 접하는 개발자 |
| **사전 지식** | 터미널 기본 사용법, 아무 언어 1개 이상 경험 |
| **시간** | 강의당 1.5~2시간 (총 6강, 약 10~12시간) |
| **형태** | 실습 중심 워크샵 (라이브 코딩 + 핸즈온) |
| **준비물** | 노트북, Anthropic API 키 또는 Claude Pro/Max 구독 |

## 커리큘럼

| 강 | 제목 | 핵심 내용 | 시간 |
|----|------|-----------|------|
| **0강** | [Claude Code 소개](sessions/00-introduction.md) | 데모, 핵심 개념, 첫 실행 | 1h |
| **1강** | [환경 세팅 & 안전장치](sessions/01-environment-setup.md) | WSL2/macOS, safe-rm, 권한 관리 | 1.5~2h |
| **2강** | [CLAUDE.md 작성](sessions/02-claude-md.md) | Global/Project 설정, 실전 작성 | 1.5~2h |
| **3강** | [Hook 설정](sessions/03-hooks.md) | PreToolUse, PostToolUse, 자동화 | 1.5~2h |
| **4강** | [Custom Skills](sessions/04-custom-skills.md) | Slash Command, 프롬프트 템플릿 | 1.5~2h |
| **5강** | [MCP 서버 연동](sessions/05-mcp-servers.md) | 외부 도구 연결, Playwright 등 | 1.5~2h |
| **6강** | [종합 실습 & 고급 패턴](sessions/06-advanced-patterns.md) | 전체 통합, 에이전트 패턴, 나만의 워크플로 | 2h |

## 커리큘럼 설계 원칙

| 원칙 | 이유 |
|------|------|
| 데모 먼저, 설명 나중 | "이걸 왜 배워야 하지?" 동기부여 |
| 안전장치를 권한보다 먼저 | 사고 방지 + 교육적 순서 |
| CLAUDE.md를 Hook보다 먼저 | 가장 체감 효과가 큰 것부터 |
| 매 강의 실습 포함 | 따라치기 → 변형 → 직접 만들기 |
| 강사 설정 공개는 이해 후에 | 단순 버전 먼저 → 강사 버전 해부 |

## 수강 후 얻는 것

- 나만의 `CLAUDE.md` 시스템 설정
- 안전한 자동 실행 환경 (`--dangerously-skip-permissions` + safeguard)
- 재사용 가능한 Hook & Custom Skill 세트
- MCP 서버 연동 능력
- AI-Assisted Development 워크플로 체계

## 디렉토리 구조

```
claude-workshop/
├── README.md                  # 이 파일
├── sessions/
│   ├── 00-introduction.md     # 0강: Claude Code 소개
│   ├── 01-environment-setup.md # 1강: 환경 세팅 & 안전장치
│   ├── 02-claude-md.md        # 2강: CLAUDE.md 작성
│   ├── 03-hooks.md            # 3강: Hook 설정
│   ├── 04-custom-skills.md    # 4강: Custom Skills
│   ├── 05-mcp-servers.md      # 5강: MCP 서버 연동
│   └── 06-advanced-patterns.md # 6강: 종합 실습 & 고급 패턴
└── assets/
    └── examples/              # 예제 설정 파일들
        ├── claude-md/         # CLAUDE.md 예제
        ├── hooks/             # Hook 스크립트 예제
        ├── skills/            # Custom Skill 예제
        └── mcp/               # MCP 설정 예제
```

## 라이선스

MIT License
