// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SoriAmp",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "SoriAmp", targets: ["SoriAmp"]),
    ],
    targets: [
        // 화면과 무관한 순수 로직(재생목록, 태그, EQ 프리셋, 테마 해석)은 테스트할 수 있게 분리함
        .target(name: "SoriAmpCore"),
        .executableTarget(name: "SoriAmp", dependencies: ["SoriAmpCore"]),
        .testTarget(name: "SoriAmpCoreTests", dependencies: ["SoriAmpCore"]),
    ]
)
