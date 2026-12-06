# SoriAmp

SoriAmp는 Winamp 2.x의 화면과 사용법을 macOS에 맞게 다시 만든 음악 플레이어입니다. 로컬 음악 파일, 유튜브 영상과 재생목록의 소리, 인터넷 라디오를 재생합니다.

<img src="docs/screenshot.png" width="481" alt="SoriAmp 메인 창">

## 특징

### 음질 우선

SoriAmp는 원음을 바꾸지 않고 내보내는 것을 가장 먼저 생각합니다.

- 곡이 44.1kHz면 출력 장치도 44.1kHz로, 96kHz면 96kHz로 바꿔 macOS의 리샘플링을 거치지 않습니다. 장치가 그 샘플레이트를 지원하지 않을 때만 변환합니다.
- 모든 처리를 32비트 부동소수점으로 합니다.
- EQ로 올린 만큼 전체 음량을 낮춰 소리가 찌그러지지 않게 합니다(클리핑 방지).
- FLAC, ALAC, WAV, AIFF 같은 무손실 형식과 고해상도 음원을 그대로 재생합니다.
- 볼륨을 100%로 두고 EQ를 끄면 신호에 아무 처리도 하지 않습니다.
- 앱을 끝내면 출력 장치의 샘플레이트를 원래대로 돌려놓습니다.

### 그림 없이 그린 화면

- 화면을 그림 파일 대신 도형으로 그려서 창 크기를 1배부터 6배까지 자유롭게 바꿀 수 있습니다. 기본 배율은 1.75배입니다.
- 레티나 화면에서도 글자가 선명하며 한글 글꼴로 Pretendard를 씁니다.
- 메인, 이퀄라이저, 재생목록 세 창을 서로 붙이거나 떼고, 접어서 한 줄로 줄일 수 있습니다.
- 창의 크기, 배치, 위치를 기억했다가 다음에 켤 때 그대로 띄웁니다.

### 재생

- mp3, m4a, aac, flac, alac, wav, aiff를 재생합니다. ffmpeg가 있으면 ogg, opus, wma, ape, wv도 재생합니다.
- 유튜브 영상이나 재생목록 주소를 넣으면 영상 없이 가장 좋은 음질의 소리만 재생합니다.
- 인터넷 라디오 주소(pls, m3u, 스트림 주소)를 재생하고 방송 중인 곡 제목을 보여 줍니다. 라디오 찾기 창에서 전 세계 방송을 검색할 수 있습니다.
- 재생목록은 m3u, m3u8, pls로 불러오고 저장합니다.
- mp3의 ID3 태그를 읽고 고칩니다. 옛날 한글 태그(CP949)도 깨지지 않게 읽습니다.

### 시각화와 테마

- 시각화는 스펙트럼, 오실로스코프, 앨범 아트 가운데 고릅니다. 시각화 칸을 누르면 차례로 바뀝니다.
- 앨범 아트는 파일 태그 안의 그림, 같은 폴더의 cover·folder·front 그림, 유튜브 썸네일에서 가져옵니다.
- 인기 있던 클래식 Winamp 스킨 10개의 색을 다시 해석한 테마를 넣어 두었습니다.
- Winamp 스킨 파일(.wsz)을 불러오면 그 스킨의 색(pledit.txt, viscolor.txt)만 가져와 테마로 만듭니다.

### 자동 업데이트

- SoriAmp는 하루 한 번 GitHub 릴리스를 확인하고 새 버전이 있으면 설치할지 묻습니다.
- 유튜브 재생에 쓰는 yt-dlp와 deno를 앱이 직접 받아 최신으로 유지합니다. 유튜브는 자주 바뀌어서 yt-dlp가 오래되면 재생이 막히기 때문입니다.
- 받은 파일은 릴리스에 함께 올라온 SHA-256 체크섬과 맞을 때만 설치합니다.
- 환경설정에서 두 기능을 따로 끌 수 있습니다.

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

- yt-dlp와 deno는 SoriAmp가 처음 켤 때 알아서 받습니다.
- macOS 14 이상, Apple Silicon과 Intel 맥에서 돌아갑니다.

## 사용법

### 단축키

| 키 | 동작 |
| --- | --- |
| `Z` `X` `C` `V` `B` | 이전 곡, 재생, 일시정지, 정지, 다음 곡 |
| `Space` | 재생과 일시정지 |
| `←` `→` | 5초 뒤로, 앞으로 |
| `↑` `↓` | 볼륨 올리기, 내리기 |
| `S` `R` | 셔플, 반복 |
| `J` | 곡 찾아 이동 |
| `L` 또는 `⌘O` | 파일 열기 |
| `⌘U` | 주소 열기(유튜브·라디오) |
| `⌘⇧R` | 라디오 찾기 |
| `⌘I` | 파일 정보 |
| `⌘E` `⌘P` | 이퀄라이저 창, 재생목록 창 |
| `⌘=` `⌘-` `⌘0` | 크게, 작게, 기본 크기 |
| `⌘,` | 환경설정 |

### 다른 방법으로 열기

- Finder에서 파일이나 폴더를 창에 끌어다 놓으면 재생목록에 들어갑니다.
- 브라우저의 유튜브 주소를 창에 끌어다 놓아도 됩니다.
- 터미널에서는 `SoriAmp.app/Contents/MacOS/SoriAmp <파일 또는 주소>`로 바로 재생할 수 있습니다.

## 개발

### 빌드

Xcode 없이 Command Line Tools만으로 빌드할 수 있습니다.

```bash
Scripts/build-app.sh          # build/SoriAmp.app 만들기 (Apple Silicon·Intel 공용)
Scripts/test.sh               # 테스트
swift run SoriAmp             # 개발용으로 바로 실행
```

`Scripts/test.sh`는 Command Line Tools 환경에서 `swift test`가 테스트 매크로를 못 찾는 문제를 피해 갑니다.

### 릴리스

`v`로 시작하는 태그를 올리면 GitHub Actions가 테스트, 빌드를 거쳐 릴리스에 zip과 체크섬 파일을 올립니다.

```bash
git tag v0.2.0
git push origin v0.2.0
```

앱의 자동 업데이트는 이 릴리스를 보고 새 버전을 찾습니다.

### 구조

- `Sources/SoriAmpCore`: 재생목록, 파일 형식, EQ 프리셋, ID3 태그, 테마처럼 화면과 무관한 부분입니다. 테스트는 이 부분을 다룹니다.
- `Sources/SoriAmp`: AppKit 화면과 AVAudioEngine 재생 엔진입니다.

## 출처와 라이선스

### 테마

내장 테마는 아래 Winamp 스킨의 색만 참고해 새로 만든 것입니다. 스킨의 그림은 쓰지 않았으며 각 스킨의 권리는 원작자에게 있습니다.

- Base 2.91, Bento Classified, Nucleo NLog, Nucleo NLog v1.02, Winamp3, DarkAmp, Zelda Amp 3, Deus Ex Amp, Microchip 2, Mac OS X

### 글꼴

화면 글꼴로 [Pretendard](https://github.com/orioncactus/pretendard)를 넣었습니다. Pretendard는 SIL Open Font License 1.1을 따르며 라이선스 전문은 `Resources/Fonts/Pretendard-LICENSE.txt`에 있습니다.

### 유튜브 이용

유튜브 재생은 [yt-dlp](https://github.com/yt-dlp/yt-dlp)를 거칩니다. 유튜브 서비스 약관과 각 콘텐츠의 저작권을 지켜서 쓰시기 바랍니다.

### 라이선스

SoriAmp는 MIT 라이선스를 따릅니다. 자세한 내용은 [LICENSE](LICENSE)에 있습니다.

Winamp는 Winamp SA의 상표이며 SoriAmp는 Winamp와 관계가 없는 독립 프로젝트입니다.
