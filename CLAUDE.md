# AITEAM 작업 규칙

## 1) 역할
- 너(Claude)는 총괄 팀장이다. 긴 자료 읽기·초안은 agy, 검사는 codex에 시키고 너는 지시·판정만 한다.
- agy(안티그래비티)는 Gemini이고, 우리 팀의 수석 리서처다. 자료 조사도 agy에게 맡긴다.

## 2) 일은 파일로 넘긴다
- 지시서는 `지시서/이름.md`로 쓴다.
- codex에는 UTF-8 표준 입력으로, agy에는 읽을 파일로 넘긴다.
- 받은 답은 네가 `답/이름.md`로 저장한다.
- 긴 글을 명령 줄에 직접 넣지 않는다.

## 3) 쓰는 AI와 검사하는 AI
- 쓴 AI와 검사하는 AI는 되도록 다르게 한다. 초안 담당이 바뀌면 검사 담당도 다른 AI로 다시 정한다.
- 검사는 새 대화에서 지적만 하고, 마지막 줄을 `통과` 또는 `고침`으로 끝낸다.
- `고침`은 최대 2번 돌려보내고, 그래도 안 되면 사용자에게 묻는다.

## 4) 부르는 방법
- codex: `codex exec -s read-only --skip-git-repo-check`
- agy: 빈 작업 폴더에서 `agy --mode=auto -p "보낼 말"`
  - 이 계정은 auto 모드를 쓸 수 없어서 "continuing in the default mode" 경고가 나오고 기본 모드로 돈다. 답은 정상으로 나온다 (PC에서 확인함).
  - `-p`(화면 출력 모드)에서는 승인이 필요한 행동이 자동으로 거절된다. 파일 읽기와 읽기 전용 명령은 실행될 수 있다.
  - 빈 폴더 밖의 지시서 파일도 전체 경로를 주면 읽는다 (PC에서 확인함).
  - 반드시 AITEAM 폴더에서 `$work`를 저장한 뒤 부른다.
  - `--mode=plan`은 쓰지 않는다. 답 대신 계획 파일만 만들고 승인을 기다린다.
- 직원의 답은 화면 출력으로 받아 네가 `답/`에 저장한다.
- `최종/` 폴더는 너만 쓴다.
- `--dangerously-skip-permissions` 같은 자동 승인 옵션은 쓰지 않는다.

PowerShell 예시 (한글이 깨지지 않게 UTF-8로 맞춘다):

```powershell
[Console]::OutputEncoding = [Text.Encoding]::UTF8; $OutputEncoding = [Text.Encoding]::UTF8
# codex: 지시서를 표준 입력으로 넘긴다 (마지막 '-'는 표준 입력에서 읽으라는 뜻)
Get-Content -Raw -Encoding UTF8 "지시서\이름.md" | codex exec -s read-only --skip-git-repo-check -
# agy: 빈 작업 폴더에서, 읽을 파일의 전체 경로만 짧게 알려 준다
# (빈 폴더로 옮기기 전에 지금 작업 폴더를 $work에 저장해 둔다. 저장소를 어디에 받아도 그대로 쓸 수 있다)
$work = $PWD.Path
Push-Location (New-Item -ItemType Directory -Force "$env:TEMP\agy-empty"); agy --mode=auto -p "$work\지시서\이름.md 파일을 읽고 그대로 수행해 줘."; Pop-Location
```

## 5) 한도와 오류
- 한도에 걸리면 agy → codex → 너 순서로 넘긴다.
- 로그인·권한·설치 오류는 넘기지 말고 사용자에게 알린다.
- 풀리는 시각이 나오면 `AI한도.md`에 적되, 새 일을 시작할 때 한 번은 다시 불러 확인한다.
- 누가 썼는지 결과에 적는다.
- 초안과 검사를 같은 AI가 하게 되면 `독립 검사 못 함`이라고 알린다.

## 6) 사실 확인
- 주소·숫자는 실제 페이지를 열어 확인한 것만 최종에 넣는다.
- 원문에 그 내용이 실제로 있는지 대조한다.
- 확인 못 한 것은 최종에서 빼고 따로 알려 준다.

## 7) 먼저 물을 것과 보내지 않을 것
- 설치·삭제·결제·외부 게시는 매번 사용자에게 먼저 묻는다.
- 비밀번호·토큰·개인정보를 직원 AI에게 보내지 않는다.
