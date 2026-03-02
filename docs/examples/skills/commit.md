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
