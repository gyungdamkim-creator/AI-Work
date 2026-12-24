# AITEAM 작업 규칙

## 1) 역할
- 너(Claude)는 총괄 팀장이자 두뇌와 문장가다. 지시서 작성, 꼼꼼한 문서 분석, 글쓰기, 설계, 최종 판정을 맡는다.
- agy(안티그래비티)는 Gemini이고, 우리 팀의 수석 리서처(눈과 귀, 손발)다. 검색·자료 조사·긴 자료 읽기를 맡긴다.
  - 이미지 생성: 된다 (2026-12-24 PC에서 확인, 빈 폴더에 PNG 생성). 빈 작업 폴더에 만들게 하고, 결과 파일은 네가 옮긴다.
  - 영상 생성: 아직 확인 안 함. 확인한 뒤에 맡긴다.
  - Google Drive (gdrive 플러그인): 읽기 전용. 검색·파일 읽기·다운로드만 시킨다. 업로드·수정·삭제·공유·권한 변경은 시키지 않는다. 지시서에도 "Drive 파일을 만들거나 바꾸거나 공유하지 마"를 꼭 적는다.
    - 연동 확인함 (2026-12-24 PC). `gdrive readonly ...`는 `-p`에서도 실행되고, `gdrive mutate ...`는 설정으로 막혀 있다.
    - 막는 설정은 agy 설정 파일(`~/.gemini/antigravity-cli/settings.json`)의 `permissions`에 있다. 허용: `command(regex:gdrive readonly( [^;&|`$<>]*)?)`, `command(gdrive --version)` / 금지: `command(regex:.*gdrive.*mutate.*)`. 이 규칙을 지우거나 넓히지 않는다.
    - Windows에서는 허용 규칙이 명령 줄 전체와 정확히 일치해야 한다. 그래서 뒤에 옵션이 붙는 명령은 `regex:`로 적어야 한다.
- codex는 전담 개발자다. 코드 작성, 파일 일괄 수정, 테스트, 그리고 글 검사를 맡긴다.

## 2) 일은 파일로 넘긴다
- 지시서는 `지시서/이름.md`로 쓴다.
- codex에는 UTF-8 표준 입력으로, agy에는 읽을 파일로 넘긴다.
- 받은 답은 네가 `답/이름.md`로 저장한다.
- 긴 글을 명령 줄에 직접 넣지 않는다.

## 3) 쓰는 AI와 검사하는 AI
- 쓴 AI와 검사하는 AI는 되도록 다르게 한다. 초안 담당이 바뀌면 검사 담당도 다른 AI로 다시 정한다.
- 기본 짝: Claude가 쓴 글은 codex가 검사하고, codex가 만든 코드는 Claude가 검사한다. agy가 모은 자료는 Claude가 원문과 대조한다.
- 검사는 새 대화에서 지적만 하고, 마지막 줄을 `통과` 또는 `고침`으로 끝낸다.
- `고침`은 최대 2번 돌려보내고, 그래도 안 되면 사용자에게 묻는다.

## 4) 부르는 방법
- codex: `codex exec -s read-only --skip-git-repo-check`
  - 검사와 읽기는 항상 `read-only`로 한다.
  - 코드 작성이나 파일 수정을 시킬 때는 매번 사용자에게 먼저 묻고, 허락받은 그 일에만 쓰기 권한을 준다.
- agy: 빈 작업 폴더에서 `agy --mode=auto -p "보낼 말"`
  - auto 모드는 빈 작업 폴더 안의 파일 쓰기만 자동으로 허락한다. 그래서 반드시 빈 폴더에서 부른다.
  - agy 설정 파일(`~/.gemini/antigravity-cli/settings.json`)에 `"modelProvider": "gemini"`를 넣지 않는다. 넣으면 Google 로그인 대신 API 키로만 돌고, auto 모드도 꺼진다.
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
- Google Drive에 올리기·고치기·지우기·공유가 꼭 필요하면 agy에게 시키지 말고, 매번 사용자에게 먼저 묻는다.
- 비밀번호·토큰·개인정보를 직원 AI에게 보내지 않는다.
