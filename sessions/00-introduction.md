# 0강: Claude Code 소개

> "AI가 내 터미널에서 코드를 짠다" — 먼저 보고, 이해하고, 직접 해보기

## 학습 목표

- [ ] Claude Code가 무엇인지 이해한다
- [ ] CLI 기반 AI 도구의 장점을 설명할 수 있다
- [ ] Claude Code를 설치하고 첫 대화를 나눌 수 있다

## 소요 시간: 1시간

| 파트 | 내용 | 시간 |
|------|------|------|
| Part 1 | 라이브 데모 | 15분 |
| Part 2 | 핵심 개념 | 15분 |
| Part 3 | 설치 & 첫 실행 | 30분 |

---

## Part 1 — 라이브 데모 (15분)

> 이 파트는 라이브 데모로 진행됩니다. Claude Code가 실제로 코드를 수정하고, Git 작업을 수행하고, 명령어를 실행하는 모습을 직접 확인합니다.

### 데모에서 관찰할 것

- Claude가 **파일을 직접 읽고, 수정하고, 명령어를 실행**하는 모습
- 자연어로 작업을 지시하면 여러 단계가 **자동으로 연결**되는 흐름
- 각 단계에서 어떤 **도구(Tool)**가 사용되는지

---

## Part 2 — 핵심 개념 (15분)

### Claude Code란?

- Anthropic이 만든 **공식 CLI 도구**
- 터미널에서 Claude와 대화하며 코드 작업을 수행
- 파일 읽기/쓰기, 명령어 실행, Git 작업 등을 **직접** 수행

### GUI 도구와의 차이

| 구분 | GUI (Cursor, Windsurf 등) | CLI (Claude Code) |
|------|---------------------------|-------------------|
| 인터페이스 | 에디터 내장 | 터미널 |
| 커스터마이징 | 제한적 | CLAUDE.md, Hook, Skill로 무제한 |
| 자동화 | 수동 조작 중심 | 스크립트/파이프라인 통합 가능 |
| 투명성 | 블랙박스 | 모든 행동이 터미널에 노출 |
| 워크플로 | 도구가 정한 방식 | 내가 정의하는 방식 |

### 핵심 개념 3가지

```
┌─────────────────────────────────────────────┐
│              Claude Code                     │
│                                              │
│  1. 도구 (Tools)                             │
│     └─ 파일 읽기/쓰기, Bash, Grep 등        │
│                                              │
│  2. 컨텍스트 (CLAUDE.md)                     │
│     └─ Claude의 행동을 정의하는 설정 파일    │
│                                              │
│  3. 권한 (Permissions)                       │
│     └─ 어떤 도구를 허용/차단할지             │
│                                              │
└─────────────────────────────────────────────┘
```

**이 3가지를 이 워크샵 전체에서 다루게 됩니다.**

---

## Part 3 — 설치 & 첫 실행 (30분)

### 사전 요구사항

- Node.js 18 이상
- Anthropic API 키 또는 Claude Pro/Max 구독

### 설치

```bash
# npm으로 설치
npm install -g @anthropic-ai/claude-code

# 설치 확인
claude --version
```

### 첫 실행

```bash
# 아무 프로젝트 디렉토리에서
cd ~/my-project
claude
```

### 기본 명령어 익히기

```
/help          — 도움말
/status        — 현재 상태 확인
/clear         — 대화 초기화
/compact       — 컨텍스트 압축
Ctrl+C         — 현재 작업 중단
Ctrl+D         — 종료
```

### 실습: 첫 대화

```
# Claude Code 실행 후 다음을 시도해보세요:

1. "이 프로젝트 구조 설명해줘"
2. "README.md 읽어줘"
3. "hello.py 파일 만들어서 Hello World 출력하는 코드 넣어줘"
4. "방금 만든 파일 실행해줘"
```

> **관찰 포인트**: Claude가 각 단계에서 어떤 "도구"를 사용하는지 주의 깊게 보세요.
> Read, Write, Bash 등의 도구 이름이 표시됩니다.

---

## 핵심 정리

| 개념 | 한 줄 요약 |
|------|-----------|
| Claude Code | 터미널에서 AI와 함께 코딩하는 CLI 도구 |
| Tools | Claude가 실제로 작업을 수행하는 수단 (Read, Write, Bash 등) |
| CLAUDE.md | Claude의 행동 규칙을 정의하는 설정 파일 |
| Permissions | Claude가 사용할 수 있는 도구의 범위 |

## 다음 강의 예고

> **1강: 환경 세팅 & 안전장치** — Claude에게 "자유"를 주기 전에, 먼저 "울타리"를 세운다.

---

## 참고 자료

- [Claude Code 공식 문서](https://docs.anthropic.com/en/docs/claude-code)
- [Claude Code GitHub](https://github.com/anthropics/claude-code)
