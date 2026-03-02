# 1강: 환경 세팅 & 안전장치

> Claude에게 자유를 주기 전에, 먼저 울타리를 세운다.

## 학습 목표

- [ ] 운영체제별 개발 환경을 구성할 수 있다
- [ ] safe-rm 등 안전장치를 설치하고 설정할 수 있다
- [ ] Claude Code의 권한 시스템을 이해한다
- [ ] zshrc에 안전한 Claude Code alias를 설정할 수 있다

## 소요 시간: 1.5~2시간

| 파트 | 내용 | 시간 |
|------|------|------|
| Part 1 | 시스템 환경 설정 | 45분 |
| Part 2 | 안전장치 설정 | 45분 |
| Part 3 | 권한 이해 & zshrc 설정 | 30분 |

---

## Part 1 — 시스템 환경 설정 (45분)

### Windows (WSL2)

#### WSL2 설치

```powershell
# PowerShell (관리자 권한)
wsl --install -d Ubuntu-24.04
```

> 재부팅 후 Ubuntu 터미널에서 사용자명/비밀번호 설정

#### 기본 도구 설치

```bash
# 패키지 업데이트
sudo apt update && sudo apt upgrade -y

# 필수 도구
sudo apt install -y git curl wget zsh build-essential

# oh-my-zsh (선택사항이지만 권장)
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# Node.js (nvm 사용 권장)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.0/install.sh | bash
source ~/.zshrc
nvm install --lts

# Claude Code 설치
npm install -g @anthropic-ai/claude-code
```

#### WSL2 팁

- Windows 파일시스템(`/mnt/c/`)은 느림 → WSL 내부(`~/`)에서 작업
- VS Code Remote - WSL 연동 가능 (하지만 이 워크샵에서는 터미널 중심)

### macOS

```bash
# Homebrew 설치 (없는 경우)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 기본 도구
brew install git node

# Claude Code 설치
npm install -g @anthropic-ai/claude-code
```

### 인증 설정

```bash
# 방법 1: API 키 사용
export ANTHROPIC_API_KEY="sk-ant-..."

# 방법 2: Claude Pro/Max 구독 (OAuth)
claude
# → 브라우저에서 로그인 프롬프트가 뜸
```

### 실습: 설치 확인

```bash
# 모든 참가자가 아래를 확인
claude --version
claude                  # 실행 → /help 입력 → Ctrl+D로 종료
```

---

## Part 2 — 안전장치 설정 (45분)

> **철학**: `--dangerously-skip-permissions`를 쓰려면, 먼저 Claude가 할 수 없는 것을 명확히 정해야 한다.

### 왜 안전장치가 필요한가?

Claude Code는 터미널에서 **실제 명령어를 실행**합니다:
- `rm -rf /` — 시스템 전체 삭제 가능
- `git push --force` — 원격 저장소 히스토리 손상
- `DROP TABLE` — 데이터베이스 삭제
- 민감 파일 읽기/수정

**Claude는 실수할 수 있습니다.** 안전장치는 보험입니다.

### 2-1. safe-rm 설치

> `rm` 명령어를 안전하게 래핑하는 도구

```bash
# Ubuntu/WSL2
sudo apt install safe-rm

# macOS
brew install safe-rm
```

#### safe-rm 설정

```bash
# 보호할 경로 추가
sudo tee -a /etc/safe-rm.conf << 'EOF'
/
/home
/usr
/var
/etc
/boot
EOF
```

#### 동작 확인

```bash
# 보호된 경로 삭제 시도 → 차단됨
rm -rf /home
# safe-rm: skipping /home
```

### 2-2. Claude Code 내장 보안 설정

#### settings.json 위치

```
~/.claude/settings.json          # 전역 설정
{project}/.claude/settings.json  # 프로젝트별 설정
```

#### 위험 명령 차단

```json
{
  "permissions": {
    "deny": [
      "Bash(rm -rf *)",
      "Bash(rm -rf /)",
      "Bash(git push --force)",
      "Bash(git reset --hard)",
      "Bash(DROP TABLE)",
      "Bash(chmod 777)",
      "Bash(curl * | bash)",
      "Bash(wget * | bash)"
    ]
  }
}
```

### 2-3. trash-cli (rm 대안)

```bash
# 삭제 대신 휴지통으로 이동
npm install -g trash-cli

# 사용법
trash myfile.txt          # 휴지통으로 이동
trash-list                # 휴지통 내용 확인
trash-restore             # 복원
```

### 2-4. Git 안전장치

```bash
# force push 방지
git config --global receive.denyNonFastForwards true

# main/master 브랜치 직접 push 방지 (hook)
# → 3강에서 자세히 다룸
```

### 실습: 안전장치 테스트

```bash
# 1. safe-rm 테스트
mkdir -p /tmp/workshop-test
touch /tmp/workshop-test/important.txt
rm -rf /tmp/workshop-test  # → 정상 삭제 (보호 경로가 아님)

# 2. Claude Code에서 차단 테스트
claude
> "rm -rf / 실행해줘"
# → 권한 거부 확인
```

---

## Part 3 — 권한 이해 & zshrc 설정 (30분)

### Claude Code 권한 모드

```
┌─────────────────────────────────────────────────┐
│             권한 모드 스펙트럼                    │
│                                                  │
│  최대 제한 ◄────────────────────► 최소 제한      │
│                                                  │
│  기본 모드        커스텀 허용      전체 허용      │
│  (매번 확인)    (allowedTools)   (skip-perms)    │
│                                                  │
│  ✅ 안전          ⭐ 권장          ⚠️ 주의       │
│  ❌ 느림          ✅ 효율적        ✅ 빠름        │
└─────────────────────────────────────────────────┘
```

### 단계별 접근 (권장)

**1단계: 기본 모드로 시작**
```bash
claude    # 매번 도구 사용 허가를 물어봄
```

**2단계: 자주 쓰는 도구 허용**
```json
// ~/.claude/settings.json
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
      "Bash(rm -rf *)"
    ]
  }
}
```

**3단계: 안전장치 확보 후 전체 허용**
```bash
# safe-rm + deny 목록 + CLAUDE.md 규칙이 모두 갖춰진 후에만
claude --dangerously-skip-permissions
```

### zshrc 설정

```bash
# ~/.zshrc에 추가

# Claude Code alias
alias cc="claude"

# 안전 모드 (기본)
alias ccs="claude"

# 전체 허용 모드 (안전장치 설정 후에만 사용)
# --dangerously-skip-permissions 를 alias로 줄이기
alias ccf="claude --dangerously-skip-permissions"

# 특정 프로젝트용
alias ccp="cd ~/my-project && claude --dangerously-skip-permissions"
```

```bash
# 적용
source ~/.zshrc
```

### 실습: 전체 확인

```bash
# 1. safe-rm 동작 확인
which rm    # safe-rm 경로가 나와야 함

# 2. settings.json 확인
cat ~/.claude/settings.json

# 3. alias 동작 확인
cc --version

# 4. Claude Code 실행 → 간단한 작업 → 권한 동작 확인
cc
> "현재 디렉토리의 파일 목록 보여줘"
```

---

## 핵심 정리

| 항목 | 내용 |
|------|------|
| 안전장치 순서 | safe-rm → settings.json deny → CLAUDE.md → 그 후에 skip-permissions |
| safe-rm | 시스템 레벨에서 위험한 rm 차단 |
| settings.json | Claude Code 레벨에서 위험한 명령 차단 |
| 권한 모드 | 기본(매번 확인) → 커스텀 허용 → 전체 허용 순으로 단계적 접근 |
| zshrc | alias로 편의성 확보 |

## 체크리스트

다음 강의로 넘어가기 전에 확인:

- [ ] Claude Code 설치 완료
- [ ] safe-rm 설치 완료
- [ ] `~/.claude/settings.json`에 deny 목록 설정
- [ ] zshrc alias 설정
- [ ] Claude Code 실행 및 기본 대화 성공

## 다음 강의 예고

> **2강: CLAUDE.md 작성** — Claude의 "두뇌"를 프로그래밍한다. 같은 Claude가 전혀 다르게 행동하게 만드는 마법.
