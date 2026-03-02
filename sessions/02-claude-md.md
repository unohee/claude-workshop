# 2강: CLAUDE.md — AI의 운영체제

> 같은 Claude인데 전혀 다르게 행동하게 만드는 설정 파일

## 학습 목표

- [ ] CLAUDE.md의 역할과 로딩 순서를 이해한다
- [ ] Global과 Project-level CLAUDE.md의 차이를 설명할 수 있다
- [ ] 나만의 CLAUDE.md를 작성할 수 있다

## 소요 시간: 1.5~2시간

| 파트 | 내용 | 시간 |
|------|------|------|
| Part 1 | 개념 & 구조 | 30분 |
| Part 2 | 작성 실습 | 60분 |
| Part 3 | 실전 CLAUDE.md 분석 & 권한 열기 | 30분 |

---

## Part 1 — 개념 & 구조 (30분)

### CLAUDE.md란?

Claude Code가 시작할 때 자동으로 읽는 **설정 파일**입니다.

- Claude에게 "너는 이렇게 행동해" 라고 알려주는 문서
- 일반 마크다운 파일이지만, Claude의 시스템 프롬프트에 주입됨
- **같은 Claude 모델이 CLAUDE.md에 따라 완전히 다르게 동작**

### 비유

```
CLAUDE.md = AI의 직무 기술서(Job Description)

"너는 Python 시니어 개발자야.
 코드 수정 전에 항상 파일을 읽어.
 한국어로 응답해."
```

### 로딩 순서 (중요!)

```
1. ~/.claude/CLAUDE.md           ← 전역 (모든 프로젝트 공통)
2. {project}/CLAUDE.md           ← 프로젝트 루트
3. {project}/{subdir}/CLAUDE.md  ← 서브디렉토리 (선택)
```

**나중에 로드된 것이 앞의 것을 오버라이드하지 않음** — 모두 합쳐져서 컨텍스트에 들어감.

### Global vs Project-level

| 구분 | Global (`~/.claude/CLAUDE.md`) | Project (`./CLAUDE.md`) |
|------|-------------------------------|------------------------|
| 위치 | 홈 디렉토리 | 프로젝트 루트 |
| 적용 범위 | 모든 프로젝트 | 해당 프로젝트만 |
| 용도 | 개인 스타일, 언어, 보안 규칙 | 프로젝트 컨벤션, 기술 스택 |
| 예시 | "한국어 응답", "rm 금지" | "React 18 사용", "pytest로 테스트" |
| Git 포함 | ❌ (개인 설정) | ✅ (팀 공유 가능) |

### 데모: CLAUDE.md의 위력

```bash
# CLAUDE.md 없이
claude
> "hello" → 영어로 응답, 장황한 설명

# CLAUDE.md 추가 후 (한국어 + 간결 규칙)
claude
> "hello" → 한국어로 간결한 응답
```

---

## Part 2 — 작성 실습 (60분)

### Step 1: 최소 CLAUDE.md (5분)

가장 작은 유용한 CLAUDE.md부터 시작합니다.

```markdown
# 프로젝트 규칙

- 한국어로 응답한다
- 코드 수정 전에 반드시 파일을 먼저 읽는다
```

```bash
# 실습: 프로젝트 폴더에 생성
echo '# 프로젝트 규칙

- 한국어로 응답한다
- 코드 수정 전에 반드시 파일을 먼저 읽는다' > ~/my-project/CLAUDE.md
```

### Step 2: 기본 섹션 추가 (15분)

```markdown
# 프로젝트 규칙

## 언어
- 한국어로 응답한다
- 코드 주석도 한국어로 작성한다

## 기술 스택
- Python 3.11
- 테스트: pytest
- 패키지 관리: pip + requirements.txt

## 코드 규칙
- 코드 수정 전에 반드시 파일을 먼저 읽는다
- 요청하지 않은 리팩토링을 하지 않는다
- 최소한의 변경만 수행한다

## 금지 사항
- rm -rf 사용 금지
- 사용자 확인 없이 git push 금지
- 프로덕션 DB 직접 접근 금지
```

### Step 3: 워크플로 규칙 추가 (15분)

```markdown
## 작업 방식
- 복잡한 작업은 단계별로 나눠서 진행한다
- 각 단계를 완료한 후 결과를 보고한다
- 불확실한 부분이 있으면 추측하지 말고 질문한다

## 파일 관리
- 새 파일 생성보다 기존 파일 수정을 우선한다
- 실험 코드는 testing/ 디렉토리에 작성한다
- 임시 파일은 작업 완료 후 정리한다

## Git
- 커밋 메시지는 한국어로 작성한다
- 의미 있는 단위로 커밋한다
- 커밋 전에 반드시 diff를 확인한다
```

### Step 4: 프로젝트 특화 규칙 (15분)

> 각자의 프로젝트에 맞게 커스터마이징

**예시: 웹 프론트엔드 프로젝트**
```markdown
## 기술 스택
- Next.js 14 (App Router)
- TypeScript strict mode
- Tailwind CSS
- Zustand (상태관리)

## 컴포넌트 규칙
- 함수형 컴포넌트만 사용
- Props 타입은 interface로 정의
- 컴포넌트 파일은 PascalCase
```

**예시: 데이터 파이프라인 프로젝트**
```markdown
## 기술 스택
- Python 3.11
- pandas, polars
- SQLAlchemy + PostgreSQL
- Airflow

## 데이터 규칙
- SQL 쿼리는 파라미터 바인딩 필수 (SQL injection 방지)
- DataFrame 조작 시 원본 보존 (copy() 사용)
- 대용량 데이터는 chunk 단위 처리
```

### 실습: 나만의 CLAUDE.md 작성

```
1. 본인 프로젝트 폴더로 이동
2. CLAUDE.md 파일 생성
3. Step 1~4를 참고하여 작성
4. Claude Code 실행하여 동작 확인
5. 규칙이 잘 적용되는지 테스트
```

---

## Part 3 — 실전 CLAUDE.md 분석 & 권한 열기 (30분)

> 이 파트는 라이브로 실전 수준의 CLAUDE.md를 함께 분석합니다.

### CLAUDE.md에 넣으면 효과적인 패턴들

#### 1. 정체성 선언 — Claude의 역할을 명확히 정의

```yaml
identity:
  primary_role: "시스템 아키텍트"
  language:
    output: "korean_mandatory"
```

역할을 명확히 하면 Claude의 응답 톤과 깊이가 달라집니다.

#### 2. 금지 패턴 정의 — Claude가 "하는 척"하는 것을 차단

```python
FORBIDDEN_PATTERNS = {
    "fake_execution": ["print('완료!')"],  # 실제 작업 없이 성공 메시지
    "hidden_failures": ["except: pass"],   # 에러 숨기기
}
```

Claude가 실행 없이 성공을 보고하거나, 에러를 숨기는 것을 원천 차단합니다.

#### 3. 불확실성 처리 — 모르면 멈추게 하기

```yaml
halt_on_uncertainty:
  - "충분한 데이터 없으면 → 멈추고 질문"
  - "추측 기반 대안 제시 금지"
```

Claude가 모르면서 아는 척하는 것을 방지합니다.

### 점진적 발전 경로

```
첫 주:  5줄짜리 기본 CLAUDE.md
  ↓
1개월:  프로젝트별 규칙 추가 (30줄)
  ↓
3개월:  워크플로 + 금지 패턴 (100줄)
  ↓
6개월:  전체 시스템 정의 (200줄+)
```

> **핵심**: 처음부터 완벽하게 쓰려 하지 마세요. "Claude가 이상하게 행동했다" → "그걸 막는 규칙을 추가한다" — 이 사이클의 반복입니다.

---

## 핵심 정리

| 항목 | 내용 |
|------|------|
| CLAUDE.md | Claude의 행동을 정의하는 마크다운 파일 |
| Global | `~/.claude/CLAUDE.md` — 모든 프로젝트 공통 |
| Project | `./CLAUDE.md` — 해당 프로젝트 전용 |
| 작성 원칙 | 작게 시작 → 문제 발견 → 규칙 추가 (반복) |
| 핵심 섹션 | 언어, 기술 스택, 코드 규칙, 금지 사항, 워크플로 |

## 체크리스트

- [ ] Global CLAUDE.md (`~/.claude/CLAUDE.md`) 생성 완료
- [ ] Project CLAUDE.md (`./CLAUDE.md`) 생성 완료
- [ ] Claude 실행 후 규칙 적용 확인
- [ ] 최소 5개 이상의 규칙 작성

## 다음 강의 예고

> **3강: Hook 설정** — CLAUDE.md가 "규칙"이라면, Hook은 "자동 실행 장치"다. Claude의 모든 행동에 자동화를 건다.
