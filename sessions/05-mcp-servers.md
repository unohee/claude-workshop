# 5강: MCP 서버 연동

> Claude에 외부 도구를 연결한다 — 브라우저, DB, API 무엇이든

## 학습 목표

- [ ] MCP(Model Context Protocol)의 개념을 이해한다
- [ ] MCP 서버를 설정하고 연결할 수 있다
- [ ] Playwright MCP로 웹 자동화를 수행할 수 있다

## 소요 시간: 1.5~2시간

| 파트 | 내용 | 시간 |
|------|------|------|
| Part 1 | MCP 개념 | 30분 |
| Part 2 | MCP 서버 연결 실습 | 50분 |
| Part 3 | 활용 사례 & 확장 | 20분 |
| Part 4 | 실습 | 20분 |

---

## Part 1 — MCP 개념 (30분)

### MCP란?

**Model Context Protocol** — AI 모델이 외부 도구/데이터에 접근하는 표준 프로토콜

```
기본 Claude Code:
  Claude ←→ [Read, Write, Bash, Grep, Glob, Edit]

MCP 연동 후:
  Claude ←→ [기본 도구]
         ←→ [Playwright: 브라우저 조작]
         ←→ [Obsidian: 노트 관리]
         ←→ [DB 서버: 데이터 조회]
         ←→ [커스텀 API: 무엇이든]
```

### 비유

```
Claude Code = 스마트폰
기본 도구    = 내장 앱 (전화, 메시지, 카메라)
MCP 서버    = 설치한 앱 (카카오톡, 은행 앱, 배달 앱)
```

MCP를 연결하면 Claude가 **할 수 있는 것이 확장**됩니다.

### MCP 서버 유형

| 유형 | 설명 | 예시 |
|------|------|------|
| **커뮤니티 공개** | 누구나 사용 가능 | Playwright, Obsidian, Slack |
| **직접 개발** | 나만의 API 연결 | 사내 시스템, 커스텀 DB |
| **상용** | 유료 서비스 | 각종 SaaS 연동 |

### 통신 방식

```
stdio (표준 입출력):
  Claude Code → stdin/stdout → MCP 서버 (로컬 프로세스)
  ✅ 가장 일반적, 로컬 실행

SSE (Server-Sent Events):
  Claude Code → HTTP → MCP 서버 (원격)
  ✅ 원격 서버 연결 가능
```

### 설정 파일 위치

```
~/.claude/settings.json    ← 전역 MCP 설정
{project}/.claude/settings.json  ← 프로젝트별 MCP 설정
```

---

## Part 2 — MCP 서버 연결 실습 (50분)

### 2-1. Playwright MCP (브라우저 자동화)

> 가장 범용적이고 즉시 체감할 수 있는 MCP 서버

#### 설치 & 설정

```json
// ~/.claude/settings.json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@anthropic-ai/mcp-playwright@latest"]
    }
  }
}
```

#### 사용 가능한 도구

| 도구 | 기능 |
|------|------|
| `browser_navigate` | URL로 이동 |
| `browser_snapshot` | 페이지 접근성 스냅샷 |
| `browser_click` | 요소 클릭 |
| `browser_type` | 텍스트 입력 |
| `browser_take_screenshot` | 스크린샷 |
| `browser_evaluate` | JavaScript 실행 |

#### 실습: 웹페이지 탐색

```bash
claude
> "https://news.ycombinator.com 에 가서 오늘 상위 5개 기사 제목 알려줘"
```

Claude가 하는 일:
1. `browser_navigate` → 페이지 이동
2. `browser_snapshot` → 페이지 구조 파악
3. 텍스트 추출 → 결과 보고

#### 실습: 폼 자동 입력

```bash
claude
> "https://example-form.com 에서 이름에 '홍길동', 이메일에 'test@test.com' 입력해줘"
```

### 2-2. Obsidian MCP (노트 관리)

> Obsidian 사용자를 위한 MCP

#### 설정

```json
{
  "mcpServers": {
    "obsidian": {
      "command": "npx",
      "args": ["-y", "obsidian-mcp"],
      "env": {
        "OBSIDIAN_API_KEY": "your-api-key",
        "OBSIDIAN_HOST": "http://localhost:27124"
      }
    }
  }
}
```

#### 사용 가능한 도구

| 도구 | 기능 |
|------|------|
| `read_note` | 노트 읽기 |
| `write_note` | 노트 작성/수정 |
| `search_notes` | 노트 검색 |
| `list_directory` | 디렉토리 탐색 |

### 2-3. Linear MCP (프로젝트 관리)

> 이슈 트래킹 도구 연동

```json
{
  "mcpServers": {
    "linear": {
      "command": "npx",
      "args": ["-y", "@anthropic-ai/mcp-linear"],
      "env": {
        "LINEAR_API_KEY": "lin_api_..."
      }
    }
  }
}
```

#### 활용

```bash
claude
> "내 Linear 이슈 중 In Progress인 것 보여줘"
> "이 버그 수정 내용을 Linear 이슈에 코멘트 남겨줘"
```

### MCP 서버 동작 확인

```bash
claude
> /help   # MCP 도구가 목록에 나타나는지 확인
> "사용 가능한 MCP 도구 목록 보여줘"
```

---

## Part 3 — 활용 사례 & 확장 (20분)

### 인기 MCP 서버 목록

| MCP 서버 | 용도 | 난이도 |
|----------|------|--------|
| **Playwright** | 브라우저 자동화, 스크래핑 | ★☆☆ |
| **Obsidian** | 노트 관리 | ★☆☆ |
| **Linear** | 프로젝트/이슈 관리 | ★☆☆ |
| **Slack** | 메시지, 채널 관리 | ★★☆ |
| **PostgreSQL** | DB 조회/관리 | ★★☆ |
| **GitHub** | PR, 이슈 관리 | ★★☆ |
| **커스텀** | 나만의 API 연결 | ★★★ |

### MCP 서버 찾는 곳

- [MCP 공식 저장소](https://github.com/modelcontextprotocol/servers)
- [npm에서 mcp 검색](https://www.npmjs.com/search?q=mcp)
- [Awesome MCP Servers](https://github.com/punkpeye/awesome-mcp-servers)

### 커스텀 MCP 활용 예시

MCP의 강력함은 **어떤 API든 MCP 서버로 감싸면 Claude가 사용할 수 있다**는 점입니다.

| 도메인 | MCP로 연결하면 |
|--------|---------------|
| 증권 API | "삼성전자 현재가 알려줘" → 실시간 조회 |
| 사내 DB | "지난주 가입자 수 알려줘" → SQL 쿼리 실행 |
| 모니터링 | "서버 상태 확인해줘" → Grafana/Datadog 조회 |
| CRM | "이 고객 최근 문의 내역" → Salesforce 조회 |

### MCP 서버 직접 만들기 (개요)

```
1. MCP SDK 설치 (TypeScript 또는 Python)
2. 도구 정의 (이름, 파라미터, 설명)
3. 도구 로직 구현
4. stdio 서버로 실행
```

```python
# Python MCP 서버 최소 예시 (개요만)
from mcp.server import Server

server = Server("my-server")

@server.tool("get_weather")
async def get_weather(city: str) -> str:
    """도시의 날씨를 조회합니다"""
    # API 호출 로직
    return f"{city}의 날씨: 맑음, 22도"

server.run()
```

> 상세한 MCP 서버 개발은 이 워크샵 범위를 넘어감. 필요시 별도 세션 진행.

---

## Part 4 — 실습 (20분)

### 실습 과제

**기본 (필수)**:
1. Playwright MCP 설정 → 웹페이지 탐색
2. 원하는 웹사이트에서 정보 추출해보기

**도전 (선택)**:
3. Obsidian 또는 Linear MCP 연결
4. 두 개 이상의 MCP를 조합한 워크플로
   - 예: "Linear에서 이슈 확인 → 코드 수정 → 커밋 → 이슈에 코멘트"

### 트러블슈팅

```bash
# MCP 서버가 안 뜰 때
# 1. 의존성 확인
npx @anthropic-ai/mcp-playwright@latest --help

# 2. settings.json 문법 확인
cat ~/.claude/settings.json | jq .

# 3. Claude Code 재시작
# Ctrl+D로 종료 후 다시 실행

# 4. 로그 확인
# Claude Code 실행 시 MCP 연결 상태가 표시됨
```

---

## 핵심 정리

| 항목 | 내용 |
|------|------|
| MCP | AI가 외부 도구에 접근하는 표준 프로토콜 |
| 설정 | `settings.json`의 `mcpServers` 항목 |
| 통신 방식 | stdio (로컬) 또는 SSE (원격) |
| 핵심 가치 | Claude가 할 수 있는 것을 무한히 확장 |
| 주의사항 | API 키 관리, 비용 발생 가능성 |

## 체크리스트

- [ ] Playwright MCP 연결 성공
- [ ] 웹페이지 탐색 실습 완료
- [ ] 최소 1개 MCP 서버 직접 설정
- [ ] MCP 도구 목록 확인 방법 숙지

## 다음 강의 예고

> **6강: 종합 실습 & 고급 패턴** — 지금까지 배운 CLAUDE.md + Hook + Skill + MCP를 전부 조합해서 나만의 AI 개발 환경을 완성한다.
