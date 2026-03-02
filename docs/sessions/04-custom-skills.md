# 4강: Custom Skills (Slash Commands)

> 나만의 `/명령어`를 만든다

## 학습 목표

- [ ] Skill(Slash Command)의 구조를 이해한다
- [ ] Custom Skill을 작성하고 등록할 수 있다
- [ ] 반복 워크플로를 Skill로 자동화할 수 있다

## 소요 시간: 1.5~2시간

| 파트 | 내용 | 시간 |
|------|------|------|
| Part 1 | Skill 개념 | 20분 |
| Part 2 | Skill 만들기 | 50분 |
| Part 3 | 실전 Skill 설계 | 30분 |
| Part 4 | 실습 | 20분 |

---

## Part 1 — Skill 개념 (20분)

### Skill이란?

- Claude Code에서 `/명령어`로 호출하는 **재사용 가능한 프롬프트**
- 복잡한 지시를 한 단어로 실행
- 마크다운 파일로 작성, 디렉토리에 저장하면 자동 인식

### 비유

```
Skill = 매크로 / 바로가기 키

매번:  "변경사항을 확인하고, 시맨틱 커밋 메시지를 한국어로 작성하고,
        diff를 분석해서 적절한 prefix를 붙이고..."

Skill: /commit
```

### Hook vs Skill

| 구분 | Hook | Skill |
|------|------|-------|
| 실행 방식 | 자동 (이벤트 트리거) | 수동 (`/명령어` 호출) |
| 목적 | 행동 감시/제어 | 복잡한 작업 자동화 |
| 형태 | Shell 스크립트 | 마크다운 프롬프트 |
| 예시 | 위험 명령 차단 | `/commit`, `/refactor` |

### 저장 위치

```
~/.claude/commands/              ← 전역 (모든 프로젝트)
{project}/.claude/commands/      ← 프로젝트별
```

파일명이 곧 명령어 이름:
```
~/.claude/commands/commit.md     → /commit
~/.claude/commands/refactor.md   → /refactor
~/.claude/commands/status.md     → /status
```

---

## Part 2 — Skill 만들기 (50분)

### 2-1. 첫 번째 Skill: `/hello`

> 가장 단순한 Skill로 구조 이해

```markdown
# ~/.claude/commands/hello.md

현재 프로젝트의 상태를 간단히 요약해주세요:
1. 프로젝트 이름과 기술 스택
2. 최근 Git 변경사항 (최근 3개 커밋)
3. 현재 브랜치
```

```bash
# 실행
claude
> /hello
```

### 2-2. 변수 사용: `$ARGUMENTS`

Skill에서 `$ARGUMENTS`를 사용하면 명령어 뒤에 입력한 텍스트가 주입됩니다.

```markdown
# ~/.claude/commands/explain.md

다음 파일 또는 코드를 분석해서 설명해주세요: $ARGUMENTS

설명 형식:
1. 이 코드/파일의 목적
2. 주요 로직 흐름
3. 의존성 관계
4. 개선 가능한 부분 (있다면)

한국어로, 간결하게 설명해주세요.
```

```bash
# 실행
claude
> /explain src/main.py
> /explain "이 함수가 뭘 하는 건지 모르겠어"
```

### 2-3. 실전 Skill: `/commit`

```markdown
# ~/.claude/commands/commit.md

Git 커밋을 수행합니다. 다음 절차를 따르세요:

## 1단계: 상태 확인
- `git status`로 변경된 파일 확인
- `git diff`로 변경 내용 분석
- `git log --oneline -5`로 최근 커밋 스타일 확인

## 2단계: 커밋 메시지 작성
다음 규칙을 따르세요:
- Conventional Commits 형식: `type(scope): 설명`
- type: feat, fix, refactor, docs, test, chore, style, perf
- 설명은 한국어로 작성
- 50자 이내 제목, 필요시 본문 추가

## 3단계: 커밋 실행
- 관련 파일만 선택적으로 `git add` (git add -A 금지)
- 민감 파일 (.env, credentials 등) 포함 여부 확인
- 커밋 메시지를 사용자에게 보여주고 승인 받기
- 승인 후 커밋 실행

## 4단계: 결과 보고
- 커밋 해시, 변경 파일 수, 추가/삭제 라인 수 보고

$ARGUMENTS
```

```bash
claude
> /commit
> /commit "로그인 버그 수정 관련 변경만 커밋"
```

### 2-4. 실전 Skill: `/status`

```markdown
# ~/.claude/commands/status.md

현재 프로젝트의 전체 상태를 점검합니다.

## 점검 항목

### Git 상태
- 현재 브랜치, 커밋되지 않은 변경사항
- 원격 저장소와의 동기화 상태

### 프로젝트 건강 상태
- 빌드/컴파일 가능 여부 확인
- 테스트 실행 결과 (있다면)
- 린트/포맷 검사 (설정 있다면)

### 보고 형식
간결한 표 형식으로 보고:
| 항목 | 상태 | 비고 |
|------|------|------|
| ... | ✅/⚠️/❌ | ... |
```

### 2-5. 실전 Skill: `/refactor`

```markdown
# ~/.claude/commands/refactor.md

다음 대상을 리팩토링합니다: $ARGUMENTS

## 리팩토링 절차

### 1단계: 현재 상태 분석
- 대상 코드를 읽고 현재 구조 파악
- 문제점 또는 개선점 식별
- 영향 받는 다른 파일/모듈 확인

### 2단계: 리팩토링 계획 수립
- 변경할 내용을 목록으로 정리
- 각 변경의 이유 설명
- **사용자 승인 후 진행**

### 3단계: 실행
- 한 번에 하나씩 변경
- 각 변경 후 기존 기능이 깨지지 않았는지 확인

### 4단계: 검증
- 테스트 실행 (있다면)
- 변경 전/후 비교 요약

## 규칙
- 동작을 변경하지 않는다 (behavior-preserving)
- 한 번에 너무 많이 바꾸지 않는다
- 불확실하면 멈추고 질문한다
```

---

## Part 3 — 실전 Skill 설계 (30분)

### Skill 설계 패턴

#### 패턴 1: 체크리스트형

```markdown
# 정해진 순서대로 항목을 점검
1. X 확인
2. Y 확인
3. 결과 보고
```

**적합한 용도**: `/audit`, `/status`, `/review`

#### 패턴 2: 워크플로형

```markdown
# 여러 단계를 순서대로 실행
## 1단계: 분석
## 2단계: 계획 (사용자 승인)
## 3단계: 실행
## 4단계: 검증
```

**적합한 용도**: `/commit`, `/refactor`, `/deploy`

#### 패턴 3: 분석형

```markdown
# 대상을 분석하고 보고
$ARGUMENTS를 다음 관점에서 분석:
- 관점 A
- 관점 B
- 관점 C

보고 형식: 표, 목록 등
```

**적합한 용도**: `/explain`, `/review-pr`, `/audit`

#### 패턴 4: 생성형

```markdown
# 무언가를 생성
$ARGUMENTS에 대해 다음을 생성:
- 규칙 1
- 규칙 2

출력 형식: ...
```

**적합한 용도**: `/test` (테스트 생성), `/docs` (문서 생성)

### 좋은 Skill 작성 팁

| 원칙 | 설명 |
|------|------|
| **명확한 절차** | Claude가 정확히 무엇을 해야 하는지 단계별로 |
| **승인 게이트** | 중요한 변경 전에 사용자 확인 단계 포함 |
| **결과 형식 지정** | 출력 포맷을 명시 (표, 목록, 코드 등) |
| **$ARGUMENTS 활용** | 유연성 확보 |
| **실패 처리** | "불확실하면 멈추고 질문" 규칙 포함 |

### 실전 Skill 아이디어

위 4가지 패턴을 조합하면 다양한 Skill을 만들 수 있습니다:

| Skill | 패턴 | 용도 |
|-------|------|------|
| `/commit` | 워크플로형 | 시맨틱 커밋 자동 생성 |
| `/status` | 체크리스트형 | 프로젝트 상태 점검 |
| `/refactor` | 워크플로형 | 안전한 리팩토링 |
| `/audit` | 분석형 | 코드 감사 |
| `/test` | 생성형 | 테스트 코드 자동 생성 |
| `/docs` | 생성형 | 문서 자동 생성 |

---

## Part 4 — 실습 (20분)

### 실습 과제

**기본 (필수)**:
1. `/hello` Skill 만들기 → 동작 확인
2. `/commit` Skill 만들기 → 실제 커밋 테스트

**도전 (선택)**:
3. 나만의 워크플로에 맞는 Skill 1개 설계 & 구현
   - 아이디어 예시:
     - `/review` — 코드 리뷰
     - `/test` — 테스트 코드 자동 생성
     - `/docs` — 문서 자동 생성
     - `/debug` — 에러 디버깅 워크플로
     - `/optimize` — 성능 최적화 분석

### 디버깅 팁

```bash
# Skill이 인식되는지 확인
claude
> /help    # 사용 가능한 명령어 목록 표시

# Skill 파일 경로 확인
ls ~/.claude/commands/
ls .claude/commands/

# Skill 내용 확인
cat ~/.claude/commands/commit.md
```

---

## 핵심 정리

| 항목 | 내용 |
|------|------|
| Skill | `/명령어`로 호출하는 재사용 프롬프트 |
| 저장 위치 | `~/.claude/commands/` (전역) 또는 `.claude/commands/` (프로젝트) |
| 파일명 | `명령어이름.md` → `/명령어이름` |
| 변수 | `$ARGUMENTS` — 명령어 뒤 텍스트 주입 |
| 설계 패턴 | 체크리스트형, 워크플로형, 분석형, 생성형 |

## 체크리스트

- [ ] `~/.claude/commands/` 디렉토리 생성
- [ ] `/hello` Skill 작성 및 동작 확인
- [ ] `/commit` Skill 작성 및 동작 확인
- [ ] 나만의 Skill 1개 이상 작성

## 다음 강의 예고

> **5강: MCP 서버 연동** — Skill이 "프롬프트 자동화"라면, MCP는 "도구 확장"이다. Claude에 브라우저, DB, API 등 외부 능력을 붙인다.
