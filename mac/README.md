# SoriAmp macOS판

macOS 14 이상, Apple Silicon과 Intel 맥에서 돌아가는 SoriAmp입니다. 기능 소개는 [저장소의 README](../README.md)에 있습니다.

## 설치

### 앱 받기

1. [릴리스 페이지](https://github.com/leekh4232/soriamp/releases/latest)에서 `SoriAmp-<버전>.zip`을 받아 풉니다.
2. `SoriAmp.app`을 응용 프로그램 폴더로 옮깁니다.
3. 처음 열 때 macOS가 "확인되지 않은 개발자" 경고를 띄웁니다. 시스템 설정 → 개인정보 보호 및 보안에서 "그래도 열기"를 누르면 그다음부터는 바로 열립니다.

SoriAmp는 Apple 개발자 인증서 대신 임시 서명을 쓰기 때문에 처음 한 번 이 과정이 필요합니다. 앱이 스스로 받는 업데이트에는 이 경고가 뜨지 않습니다.

### 필요한 도구

유튜브와 라디오, ogg·opus 같은 형식을 재생하려면 ffmpeg가 있어야 합니다.

```bash
brew install ffmpeg
```

yt-dlp와 deno는 SoriAmp가 처음 켤 때 알아서 받습니다.

## 사용법

### 단축키

| 키 | 동작 |
| --- | --- |
| `Z` `X` `C` `V` `B` | 이전 곡, 재생, 일시정지, 정지, 다음 곡 |
| `⇧Z` `⇧B` | 이전 앨범, 다음 앨범 |
| `Space` | 재생과 일시정지 |
| `←` `→` | 5초 뒤로, 앞으로 |
| `↑` `↓` | 볼륨 올리기, 내리기 |
| `S` `R` | 셔플, 반복 |
| `J` | 곡 찾아 이동 |
| `L` 또는 `⌘O` | 파일 열기 |
| `⌘U` | 주소 열기(유튜브·라디오) |
| `⌘⇧R` | 라디오 찾기 |
| `⌘I` | 파일 정보 |
| `⌘⌥E` `⌘⌥P` | 이퀄라이저 창, 재생목록 창 |
| `⌘⌥L` | 가사 창 |
| `⌘=` `⌘-` `⌘0` | 크게, 작게, 기본 크기 |
| `⌘,` | 환경설정 |

### 지금 재생 중

키보드의 재생·이전·다음 키, AirPods, 제어 센터의 "지금 재생 중"에서 SoriAmp를 조작합니다. 제어 센터에는 곡 제목, 가수, 앨범 아트, 재생 위치가 나옵니다.

### Last.fm 연결

Last.fm은 앱마다 API 키를 따로 받아야 해서 직접 만든 키를 넣어야 합니다.

1. 환경설정의 Last.fm 탭에서 "API 키 만들기 페이지 열기"를 누르고 Last.fm에 로그인해 API 계정을 만듭니다. 이름과 설명만 적으면 되고 주소 칸은 비워 둬도 됩니다.
2. 받은 API 키와 Shared secret을 넣고 "연결"을 누릅니다.
3. 브라우저에 뜬 Last.fm 페이지에서 허용한 뒤 SoriAmp의 확인 창에서 확인을 누릅니다.

비밀값과 로그인 정보는 macOS 키체인에 저장합니다. 앱을 업데이트한 뒤 처음 기록할 때 키체인 접근을 묻는 창이 뜨면 "항상 허용"을 누르면 됩니다.

### 다른 방법으로 열기

- Finder에서 파일이나 폴더를 창에 끌어다 놓으면 재생목록에 들어갑니다.
- 브라우저의 유튜브 주소를 창에 끌어다 놓아도 됩니다.
- 터미널에서는 `SoriAmp.app/Contents/MacOS/SoriAmp <파일 또는 주소>`로 바로 재생할 수 있습니다.

## 개발

### 빌드

Xcode 없이 Command Line Tools만으로 빌드할 수 있습니다. 아래 명령은 `mac` 폴더에서 실행합니다.

```bash
cd mac
Scripts/build-app.sh          # build/SoriAmp.app 만들기 (Apple Silicon·Intel 공용)
Scripts/test.sh               # 테스트
swift run SoriAmp             # 개발용으로 바로 실행
```

`Scripts/test.sh`는 Command Line Tools 환경에서 `swift test`가 테스트 매크로를 못 찾는 문제를 피해 갑니다.

### 구조

- `Sources/SoriAmpCore`: 재생목록, 파일 형식, EQ 프리셋, ID3 태그, 테마처럼 화면과 무관한 부분입니다. 테스트는 이 부분을 다룹니다.
- `Sources/SoriAmp`: AppKit 화면과 AVAudioEngine 재생 엔진입니다.
- 글꼴은 저장소 맨 위 `Resources/Fonts`에서 가져와 앱에 넣습니다.
