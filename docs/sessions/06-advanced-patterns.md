# 6강: 종합 실습 & 고급 패턴

> 전체를 조합해서 나만의 AI 개발 환경을 완성한다

## 학습 목표

- [ ] 지금까지 배운 전체 구성을 통합할 수 있다
- [ ] Task 에이전트, 백그라운드 작업 등 고급 패턴을 이해한다
- [ ] 나만의 완성된 Claude Code 환경을 갖추고 활용할 수 있다

## 소요 시간: 2시간

| 파트 | 내용 | 시간 |
|------|------|------|
| Part 1 | 전체 복습 & 통합 | 30분 |
| Part 2 | 고급 패턴 | 30분 |
| Part 3 | 종합 실습 | 60분 |

---

## Part 1 — 전체 복습 & 통합 (30분)

### 지금까지 배운 것

```
┌─────────────────────────────────────────────────┐
│                 나의 Claude Code 환경             │
│                                                  │
│  ┌──────────────┐  ┌──────────────┐              │
│  │  CLAUDE.md   │  │  settings.json│             │
│  │  (행동 규칙) │  │  (권한/설정) │              │
│  └──────┬───────┘  └──────┬───────┘              │
│         │                  │                      │
│         ▼                  ▼                      │
│  ┌─────────────────────────────────┐             │
│  │         Claude Code              │             │
│  └────┬──────────┬──────────┬──────┘             │
│       │          │          │                     │
│       ▼          ▼          ▼                     │
│  ┌────────┐ ┌────────┐ ┌────────┐               │
│  │ Hooks  │ │ Skills │ │  MCP   │               │
│  │(자동화)│ │(명령어)│ │(외부툴)│               │
│  └────────┘ └────────┘ └────────┘               │
│                                                  │
│  기반: safe-rm + deny 목록 + zshrc alias         │
└─────────────────────────────────────────────────┘
```

### 각 구성요소의 역할 복습

| 구성요소 | 한 줄 요약 | 파일 위치 |
|----------|-----------|-----------|
| **CLAUDE.md** | Claude에게 "이렇게 행동해" | `~/.claude/CLAUDE.md`, `./CLAUDE.md` |
| **settings.json** | 권한, Hook, MCP 등록 | `~/.claude/settings.json` |
| **Hooks** | 자동 트리거 스크립트 | `~/.claude/hooks/` |
| **Skills** | `/명령어` 프롬프트 | `~/.claude/commands/` |
| **MCP** | 외부 도구 연결 | settings.json의 mcpServers |
| **safe-rm** | 시스템 안전장치 | OS 레벨 |

### 조합의 시너지

```
예시: 안전한 자동 커밋 워크플로

1. CLAUDE.md     → "커밋 전 반드시 diff 확인" 규칙
2. Hook          → PreToolUse에서 git push --force 차단
3. Skill         → /commit 으로 시맨틱 커밋 자동화
4. MCP (Linear)  → 커밋 후 관련 이슈에 자동 코멘트
```

```
예시: 코드 리뷰 워크플로

1. CLAUDE.md     → "리뷰 시 OWASP Top 10 체크" 규칙
2. Skill         → /review 로 체계적 리뷰 실행
3. MCP (GitHub)  → PR에 리뷰 코멘트 자동 작성
4. Hook          → 리뷰 완료 시 데스크톱 알림
```

### 체크: 내 환경 점검

```bash
# 1. CLAUDE.md 확인
cat ~/.claude/CLAUDE.md
cat ./CLAUDE.md

# 2. settings.json 확인
cat ~/.claude/settings.json | jq .

# 3. Hook 동작 확인
ls ~/.claude/hooks/

# 4. Skill 목록 확인
ls ~/.claude/commands/
ls .claude/commands/

# 5. Claude Code 실행 → 전체 확인
claude
> /help
```

---

## Part 2 — 고급 패턴 (30분)

### 2-1. Task 에이전트 (병렬 작업)

Claude Code는 **서브 에이전트**를 실행하여 작업을 병렬화할 수 있습니다.

```
사용자: "이 3개 파일 각각 분석해줘"

기본 동작:
  파일1 분석 → 파일2 분석 → 파일3 분석 (순차)

Task 에이전트:
  ┌─ 에이전트1 → 파일1 분석 ─┐
  ├─ 에이전트2 → 파일2 분석 ─┤ → 결과 종합
  └─ 에이전트3 → 파일3 분석 ─┘
```

#### CLAUDE.md에서 에이전트 활용 규칙 정의

```markdown
## 에이전트 활용
- 독립적인 분석 작업은 Task 에이전트로 병렬 처리
- 종속적인 작업은 순차 실행
- 코드베이스 탐색은 Explore 에이전트 활용
```

### 2-2. 백그라운드 작업

시간이 걸리는 작업을 백그라운드로 실행하고, 결과를 나중에 확인할 수 있습니다.

```
사용자: "테스트 전체 돌려놓고, 그 사이에 이 버그 좀 봐줘"

Claude:
  ┌─ 백그라운드: pytest 전체 실행 (5분) ─────────────┐
  │                                                    │
  ├─ 포그라운드: 버그 분석 → 수정 → 검증              │
  │                                                    │
  └─ 테스트 결과 확인 ← ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─┘
```

### 2-3. Auto-compact & 긴 대화 관리

Claude Code는 **자동 컨텍스트 압축**을 지원합니다.

```
대화가 길어지면:
  1. 자동으로 이전 대화를 요약
  2. 핵심 결정사항만 보존
  3. 코드 레퍼런스 유지
  → 사실상 무제한 대화 가능
```

#### 수동 압축

```bash
claude
> /compact        # 현재 대화를 수동으로 압축
> /compact "버그 수정에 집중해서 요약해줘"  # 특정 관점으로 압축
```

### 2-4. Auto Memory

Claude Code는 **세션 간 메모리**를 유지할 수 있습니다.

```
~/.claude/projects/{project}/memory/MEMORY.md
```

- 이전 세션에서 배운 패턴, 결정사항을 기억
- 다음 세션 시작 시 자동 로드
- 명시적으로 기억 요청 가능: "이 패턴 기억해줘"

### 2-5. 다중 인스턴스 협업

```bash
# 메인 인스턴스에서 다른 프로젝트에 작업 위임
claude -p "pykis 라이브러리에서 get_price 함수의 에러 처리 확인해줘" \
  --output-format text \
  ~/dev/tools/pykis
```

#### CLAUDE.md에서 협업 규칙 정의

```markdown
## 외부 협업
- 의존 라이브러리 수정 필요 시 사용자에게 알리고 위임
- 위임 시 필요한 정보를 프롬프트에 명시적으로 포함
```

---

## Part 3 — 종합 실습 (60분)

### 실습 목표

> 참가자 각자의 프로젝트에 전체 설정을 적용하여 "나만의 Claude Code 환경"을 완성한다.

### 실습 가이드

#### Step 1: 환경 점검 (10분)

```bash
# 체크리스트
[ ] Claude Code 최신 버전
[ ] safe-rm 동작 확인
[ ] settings.json deny 목록
[ ] zshrc alias (cc, ccf 등)
```

#### Step 2: CLAUDE.md 최종 버전 (15분)

```
1. 본인 프로젝트에 맞는 CLAUDE.md 완성
2. 필수 포함 항목:
   - 언어/응답 규칙
   - 기술 스택
   - 코드 규칙
   - 금지 사항
   - 워크플로 규칙
3. Claude 실행 → 규칙 적용 확인
```

#### Step 3: Hook 최종 설정 (10분)

```
1. 최소 2개 Hook 동작 확인:
   - UserPromptSubmit (컨텍스트 주입)
   - PreToolUse (안전장치)
2. settings.json에 등록 확인
```

#### Step 4: Skill 최종 설정 (10분)

```
1. 최소 2개 Skill 동작 확인:
   - /commit (필수)
   - /status 또는 나만의 Skill
2. 실제 작업에 사용해보기
```

#### Step 5: 통합 워크플로 테스트 (15분)

```
다음 시나리오를 실제로 수행:

1. Claude Code 실행 (alias 사용)
2. 프로젝트 상태 확인 (/status)
3. 간단한 코드 수정 요청
4. 수정 결과 확인
5. 커밋 (/commit)
6. Hook 동작 확인 (시간 표시, 안전장치)

→ 전체 흐름이 매끄럽게 동작하는지 확인
```

---

## 워크샵 마무리

### 지금까지의 여정

```
0강: Claude Code란? (설치, 첫 대화)
 ↓
1강: 환경 & 안전장치 (safe-rm, 권한)
 ↓
2강: CLAUDE.md (AI의 행동 정의)
 ↓
3강: Hook (자동 트리거)
 ↓
4강: Skill (나만의 명령어)
 ↓
5강: MCP (외부 도구 연결)
 ↓
6강: 전체 통합 (나만의 환경 완성)
```

### 앞으로의 성장 경로

```
지금:     기본 설정 완료
  ↓
1주 후:   일상 개발에 Claude Code 사용 시작
  ↓
1개월:    CLAUDE.md 규칙 10개 이상 축적
  ↓
3개월:    나만의 Skill 5개 이상, Hook 최적화
  ↓
6개월:    MCP 서버 직접 개발, 팀 공유
```

### 핵심 메시지

> **Claude Code는 "도구"가 아니라 "환경"입니다.**
>
> 설치만 하면 50%입니다. CLAUDE.md, Hook, Skill, MCP를 통해
> 나만의 방식으로 설정해야 100%의 가치를 얻습니다.
>
> 처음부터 완벽할 필요 없습니다. 매일 조금씩 개선하세요.
> "Claude가 이상하게 했다" → "그걸 막는 규칙 추가" — 이 사이클의 반복입니다.

### 이후 학습 자료

| 자료 | 링크 |
|------|------|
| Claude Code 공식 문서 | https://docs.anthropic.com/en/docs/claude-code |
| Claude Code GitHub | https://github.com/anthropics/claude-code |
| MCP 공식 스펙 | https://modelcontextprotocol.io |
| MCP 서버 모음 | https://github.com/modelcontextprotocol/servers |
| Awesome MCP | https://github.com/punkpeye/awesome-mcp-servers |

---

## 자주 묻는 질문

| 질문 | 답변 |
|------|------|
| API 비용이 얼마나 드나요? | 사용량에 따라 다름. Claude Pro/Max 구독이면 포함 |
| 회사에서 쓸 수 있나요? | 보안 정책 확인 필요. 로컬 실행이라 데이터 유출 위험은 낮음 |
| Cursor랑 같이 쓸 수 있나요? | 가능. CLI와 GUI는 각각 장점이 다름 |
| 인터넷 없이도 되나요? | API 호출이 필요하므로 인터넷 필수 |
