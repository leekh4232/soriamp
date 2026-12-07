#!/bin/bash
# 지금 운영체제에서 실행·테스트할 수 없는 판의 파일을 고치지 못하게 막는 PreToolUse 훅
# Windows에서는 mac/ 아래를, macOS에서는 windows/ 아래를 막음. 막을 때는 종료 코드 2로 이유를 알림
input=$(cat)

# 막을 폴더는 "지금 운영체제가 아닌 판"
case "$(uname -s)" in
  Darwin) here="macOS"; blocked="windows" ;;
  MINGW*|MSYS*|CYGWIN*) here="Windows"; blocked="mac" ;;
  *) exit 0 ;;
esac

# 경로 비교용: 역슬래시(JSON에서는 두 개)를 / 하나로, 소문자로, /c/… 를 c:/… 로
norm() {
  printf '%s' "$1" | tr '\\' '/' | tr -s '/' | tr 'A-Z' 'a-z' | sed -e 's#^/\([a-z]\)/#\1:/#'
}

path=$(printf '%s' "$input" | sed -n 's/.*"\(file_path\|notebook_path\)"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\2/p' | head -n 1)
[ -z "$path" ] && exit 0
p=$(norm "$path")
root=$(norm "${CLAUDE_PROJECT_DIR:-$(pwd)}")

rel=""
case "$p" in
  "$root"/*) rel="${p#"$root"/}" ;;
  /*|[a-z]:/*) rel="" ;;
  *) rel="$p" ;;
esac
# 프로젝트 경로가 다르게 적혀 비교가 안 되면, 경로 안의 "/<판>/" 위치로 판단함
if [ -z "$rel" ]; then
  case "$p" in
    */soriamp/"$blocked"/*) rel="$blocked/" ;;
  esac
fi

case "$rel" in
  "$blocked"/*)
    echo "차단: 지금은 $here 에서 작업 중이라 $blocked/ 아래 파일은 고칠 수 없음. $blocked 판은 그 운영체제에서 직접 실행·테스트할 수 있을 때만 수정함 (CLAUDE.md 「운영체제별 작업 범위」 참고)" >&2
    exit 2
    ;;
esac
exit 0
