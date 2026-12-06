#!/bin/bash
# 테스트 실행. 사용법: Scripts/test.sh
# Command Line Tools만 깔린 맥에서는 기본 빌드 시스템이 테스트 매크로 플러그인을 가끔 못 찾음
# 그래서 native 빌드 시스템에 Testing 프레임워크와 매크로 플러그인 경로를 직접 알려 줌
set -euo pipefail
cd "$(dirname "$0")/.."

DEV="$(xcode-select -p)"
if [[ "$DEV" == *CommandLineTools* ]]; then
    F="$DEV/Library/Developer/Frameworks"
    P="$DEV/usr/lib/swift/host/plugins/testing"
    exec swift test --build-system native \
        -Xswiftc -F -Xswiftc "$F" -Xswiftc -plugin-path -Xswiftc "$P" -Xlinker -rpath -Xlinker "$F"
fi
exec swift test
