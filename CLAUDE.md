# SoriAmp 작업 지침

SoriAmp는 macOS판(`mac/`)과 Windows판(`windows/`)으로 나뉜 Winamp 스타일 음악 플레이어임. 두 판은 기능이 같지만 코드는 따로임

## 운영체제별 작업 범위

### 원칙

- Windows판(`windows/`)은 Windows에서만 수정함
- macOS판(`mac/`)은 macOS에서만 수정함
- 지금 운영체제에서 직접 빌드·실행·테스트할 수 없는 판의 코드는 읽기만 하고 고치지 않음
- 이유: 확인할 수 없는 수정은 빌드가 깨지거나 동작이 틀려도 알아챌 방법이 없음

### 작업 전 확인

- 작업을 시작하기 전에 지금 운영체제를 확인함(`uname -s`가 `Darwin`이면 macOS, `MINGW`·`MSYS`로 시작하면 Windows)
- 요청이 다른 운영체제 판의 수정을 요구하면 고치지 말고 사용자에게 알림
- 두 판에 같은 기능을 넣어야 하면 지금 운영체제 판만 구현하고, 다른 판에서 할 일을 사용자에게 남김

### 차단 장치

- `.claude/hooks/guard-platform.sh`가 Edit·Write 도구로 다른 판의 파일을 고치려 하면 막음
- 이 훅을 끄거나 고쳐서 제약을 피하지 않음
- 셸 명령(`sed -i`, `cat >`, `mv`, `rm`, `git mv` 등)으로 다른 판의 파일을 바꾸는 것도 같은 규칙으로 금지함. 훅이 셸 명령까지는 막지 못하므로 스스로 지킴

### 함께 쓰는 부분

- `Resources/Fonts/`, 맨 위 `README.md`, `.github/workflows/release.yml`은 어느 운영체제에서나 수정할 수 있음
- 단, 다른 판의 빌드에 영향을 주는 수정(예: 릴리스 워크플로의 그 판 작업, 글꼴 파일 이름)은 사용자에게 그 판에서 확인이 필요하다고 알림

## 판별 빌드·테스트

### macOS판

- `cd mac && Scripts/test.sh`로 테스트함
- `Scripts/build-app.sh [버전]`으로 `build/SoriAmp.app`을 만듦

### Windows판

- `powershell -ExecutionPolicy Bypass -File windows\Scripts\build.ps1`로 테스트와 빌드를 함께 함
- 결과는 `windows\build\SoriAmp\SoriAmp.exe`임
- 경로의 `[코딩]`처럼 대괄호가 든 경로는 PowerShell에서 `-LiteralPath`로 다룸
