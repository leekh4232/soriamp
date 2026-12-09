# Mac판 메뉴 막대 아이콘(트레이) 작업 지시서

Windows판 v0.2.1에 넣은 "닫아도 트레이에 남기"와 "트레이 아이콘 오른쪽 클릭 메뉴"를 Mac판(`mac/`)에 같게 구현하고 릴리스하는 작업임. Mac 컴퓨터에서 이 저장소를 받아 이 문서대로 수행함

## 작업 순서

### 1. 준비

- `git pull`로 최신 `main`을 받음
- `uname -s`가 `Darwin`인지 확인함
- `mac/` 아래 파일만 고침. `windows/`는 읽기만 함(CLAUDE.md 규칙)
- 참고 구현: 커밋 `7734955`(`git show 7734955`)

### 2. 구현

- 아래 「요구 사항」과 「Mac판 수정 위치」를 따름

### 3. 확인

- `cd mac && Scripts/test.sh`로 테스트함
- `Scripts/build-app.sh`로 `build/SoriAmp.app`을 만들어 실행함
- 「직접 확인할 항목」을 모두 눌러 봄

### 4. 마무리와 릴리스

- `mac/README.md` 사용법 절에 `### 메뉴 막대 아이콘` 절을 추가함(Windows판 `windows/README.md`의 `### 트레이` 절과 같은 내용)
- 이 지시서(`MAC-TRAY-TASK.md`)를 지우는 것까지 한 커밋에 담음
- 커밋 메시지 예: `Mac판: 닫아도 메뉴 막대에 남기, 메뉴 막대 아이콘 메뉴`
- `main`에 push한 뒤 `v0.2.2` 태그를 push함. 릴리스 워크플로가 Mac·Windows 두 판을 모두 빌드해 올림
- `gh run watch`로 두 작업(`build`, `windows`)이 모두 성공했는지, 릴리스에 zip 4개가 올라갔는지 확인함

## 요구 사항

Windows판과 같은 동작이 기준임. macOS에서는 트레이 대신 메뉴 막대 오른쪽의 상태 아이콘(`NSStatusItem`)을 씀

### 닫기 동작

- 메인 창의 닫기 버튼을 누르면 앱을 끝내지 않고 세 창(메인·EQ·재생목록)을 모두 숨김
- 재생은 끊기지 않고 계속됨
- 앱을 끝내는 길은 메뉴의 `종료`(메인 창 오른쪽 클릭 메뉴, 메뉴 막대 아이콘 메뉴)와 `⌘Q`뿐임
  - `⌘Q`는 macOS 관례대로 실제 종료로 둠(Windows의 `Alt+F4`와 다름)
- 메인 창 오른쪽 클릭 메뉴의 `종료` 바로 위에 `메뉴 막대로 숨기기` 항목을 추가함
- 처음 숨길 때 한 번만 "SoriAmp는 메뉴 막대에서 계속 실행 중, 아이콘을 누르면 창이 다시 열림, 끝내려면 아이콘 메뉴의 [종료]" 안내를 보여 줌
  - 한 번 보였는지는 `UserDefaults`의 `trayHintShown`에 저장함
  - 알림 권한이 필요한 `UserNotifications`는 쓰지 않음. 한 번만 뜨는 `NSAlert` 정도로 충분함

### 숨김과 다시 열기

- 숨길 때 보이던 EQ·재생목록 창만 기억했다가 다시 열 때 함께 띄움
- 숨긴 동안 `save()`가 `visible.eq`·`visible.playlist`를 `false`로 덮어쓰면 안 됨
  - 숨기기 직전에 `save()`를 한 번 부르고 숨긴 동안에는 보임 여부를 저장하지 않거나 기억해 둔 값으로 저장함
  - 이 상태로 `종료`해도 다음 실행 때 EQ·재생목록 창이 숨기기 전과 같이 떠야 함
- 숨긴 동안에는 창 다시 그리기를 건너뛰되, `PlayerController.shared.tick()`은 8프레임마다 계속 부름(다음 곡 넘김·취침 타이머·Last.fm 기록이 여기에 달려 있음)
- 다시 여는 길: 메뉴 막대 아이콘 왼쪽 클릭, 아이콘 메뉴의 `SoriAmp 창 열기`, Finder에서 파일 열기, Finder나 Launchpad에서 앱을 다시 실행(`applicationShouldHandleReopen`)
- Dock 아이콘 처리(확정): 숨길 때 `NSApp.setActivationPolicy(.accessory)`로 Dock에서 빼고 다시 열 때 `.regular`로 되돌린 뒤 `NSApp.activate(ignoringOtherApps: true)`를 부름
  - Windows판은 숨기면 작업 표시줄에서 사라지므로 같은 동작임
  - `.accessory`에서는 Dock 아이콘이 없으므로 다시 여는 길은 메뉴 막대 아이콘뿐임
- 최소화(대역 창 `minimizeProxy`) 상태에서 `메뉴 막대로 숨기기`를 누르면, 대역 창을 먼저 치우고 숨김. 다시 열 때 Dock에 대역 창이 남아 있으면 안 됨

### 메뉴 막대 아이콘

- 앱이 켜지면 항상 표시하고 종료할 때 `NSStatusBar.system.removeStatusItem`으로 지움
- 아이콘: 메뉴 막대 밝기에 맞춰 색이 바뀌도록 템플릿 이미지(`isTemplate = true`)를 씀. 예: `NSImage(systemSymbolName: "music.note", accessibilityDescription: "SoriAmp")`
- 왼쪽 클릭: 숨긴 창을 다시 열고 앞으로 가져옴(`bringAllToFront`)
- 오른쪽 클릭(또는 `control`+클릭): 아래 메뉴를 띄움
  - 구현 예: `button.sendAction(on: [.leftMouseUp, .rightMouseUp])`로 받아 `NSApp.currentEvent?.type`을 보고 오른쪽이면 `statusItem.menu`를 잠시 붙여 `button.performClick(nil)` 뒤 `menu = nil`로 되돌림
- 마우스를 올리면 지금 곡 제목을 보여 줌(`button.toolTip`). 재생 중이면 앞에 `▶ `를 붙이고 곡이 없으면 `SoriAmp`
  - `.soriChanged` 알림을 받아 바뀔 때만 고침

### 아이콘 메뉴 항목

메뉴를 열 때마다 지금 상태로 다시 만듦(`NSMenuDelegate`의 `menuNeedsUpdate` 등). 항목과 순서는 Windows판과 같음

- 지금 곡 제목(누를 수 없음, 60자 넘으면 `…`로 자름). 곡이 없으면 `재생할 곡 없음`
- 구분선
- `재생` 또는 `일시정지`(재생 중이면 `일시정지`만, 아니면 `재생`만 보임)
- `정지`, `이전 곡`, `다음 곡`, `이전 앨범`, `다음 앨범`
- 구분선
- `셔플`, `반복`(켜져 있으면 체크 표시)
- `취침 타이머` 하위 메뉴: 기존 `Menus.sleepItems()`를 씀
- `출력 장치` 하위 메뉴: 기존 `Menus.outputItems()`를 씀
- 구분선
- `파일 열기…`, `폴더 열기…`, `주소 열기 (유튜브·라디오)…`, `가사`, `환경설정…`
- 구분선
- 숨긴 상태면 `SoriAmp 창 열기`, 아니면 `메뉴 막대로 숨기기`
- `종료`
- 숨긴 상태에서 파일 열기·환경설정 같은 창을 띄울 때는 `NSApp.activate(ignoringOtherApps: true)`를 먼저 불러 그 창이 앞에 오게 함

## Mac판 수정 위치

줄 번호는 이 문서를 쓸 때(커밋 `7734955` 기준) 값임

### `mac/Sources/SoriAmp/UI/MainView.swift`

- 462행 `case "close": NSApp.terminate(nil)`을 숨기기 호출로 바꿈

### `mac/Sources/SoriAmp/UI/WindowManager.swift`

- 숨김 상태(`inTray`), 숨기기 전에 보이던 창 목록, `hideToTray()`·다시 열기 함수를 추가함
- 46행 `tick()`: 숨긴 동안 다시 그리기를 건너뜀
- 72행 `isVisible`, 280행 `save()`: 숨긴 동안 보임 여부 저장 처리
- 361행 `bringAllToFront()`: 숨긴 상태면 먼저 다시 엶

### `mac/Sources/SoriAmp/UI/Menus.swift`

- 63행 `종료` 위에 `메뉴 막대로 숨기기`를 추가함
- 메뉴 막대 아이콘 메뉴를 만드는 함수를 추가함. 기존 `ActionItem`, `submenu`, `sleepItems()`, `outputItems()`를 다시 씀

### `mac/Sources/SoriAmp/main.swift`

- `applicationDidFinishLaunching`에서 메뉴 막대 아이콘을 만듦
- `application(_:open:)`: 숨긴 상태면 곡을 추가한 뒤 `bringAllToFront()`로 창을 다시 엶
- `applicationShouldHandleReopen`은 지금처럼 `bringAllToFront()`를 부르면 숨긴 상태도 풀림
- `applicationWillTerminate`에서 메뉴 막대 아이콘을 지움

### 새 파일

- 메뉴 막대 아이콘은 `mac/Sources/SoriAmp/UI/StatusItem.swift`처럼 따로 둠(Windows판 `windows/src/App/UI/TrayIcon.cs`에 해당)

## 직접 확인할 항목

- 재생 중에 메인 창 닫기 버튼 → 창 세 개가 사라지고 소리는 계속 남
- 처음 숨길 때만 안내가 뜨고 두 번째부터는 안 뜸
- 메뉴 막대 아이콘 왼쪽 클릭 → 숨기기 전에 보이던 창만 같은 자리에 다시 뜸
- 메뉴 막대 아이콘 오른쪽 클릭 → 항목이 위 순서대로 나오고 재생·일시정지 글자와 셔플·반복 체크가 지금 상태와 맞음
- 메뉴에서 다음 곡·취침 타이머·출력 장치를 바꾸면 실제로 반영됨
- 숨긴 상태에서 `파일 열기…` → 파일 선택 창이 앞에 뜨고 고른 곡이 재생됨
- 숨긴 상태에서 곡이 끝나면 다음 곡으로 넘어감(`tick()` 동작 확인)
- 아이콘에 마우스를 올리면 지금 곡 제목이 보임
- 숨긴 상태에서 아이콘 메뉴 `종료` → 앱이 끝나고 메뉴 막대 아이콘도 사라짐. 다시 실행하면 EQ·재생목록 창이 숨기기 전 상태로 뜸
- `⌘Q`와 메인 창 메뉴의 `종료`는 바로 앱을 끝냄
- 최소화한 뒤 아이콘 메뉴 `메뉴 막대로 숨기기` → Dock에 대역 창이 남지 않음
- 숨기면 Dock 아이콘과 `⌘Tab` 목록에서 SoriAmp가 빠지고, 다시 열면 둘 다 돌아옴
- 숨긴 상태에서 Finder로 음악 파일을 열면 Dock 아이콘이 돌아오고 창이 다시 뜸

## 참고: Windows판 구현 요약

- `windows/src/App/UI/TrayIcon.cs`: 트레이 아이콘 생성, 풍선 도움말 곡 제목, 첫 숨김 안내, 종료 때 제거
- `windows/src/App/UI/WindowManager.cs`: `InTray`, `HideToTray()`, `ShowFromTray()`, 숨긴 동안 `Save()`가 보임 여부를 덮어쓰지 않게 함
- `windows/src/App/UI/SkinForm.cs`: 사용자가 메인 창을 닫으면 `Program.Quitting`이 아닐 때 트레이로 숨김
- `windows/src/App/UI/Menus.cs`: `TrayMenu()`가 열 때마다 항목을 다시 만듦
- `windows/src/App/Program.cs`: `Quit()`이 `Quitting`을 켠 뒤 닫음, 종료 때 트레이 아이콘 제거
