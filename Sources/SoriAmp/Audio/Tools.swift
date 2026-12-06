import Foundation

/// 외부 도구(yt-dlp, ffmpeg, ffprobe) 찾기와 실행
/// Finder에서 실행한 앱은 PATH가 짧아서 Homebrew·pyenv 경로를 직접 살펴봄
enum Tools {
    private static var cache: [String: String] = [:]
    private static let lock = NSLock()

    static func path(_ name: String) -> String? {
        lock.lock()
        if let p = cache[name] { lock.unlock(); return p }
        lock.unlock()
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let dirs = ["/opt/homebrew/bin", "/usr/local/bin", "\(home)/.local/bin", "\(home)/.pyenv/shims",
                    "\(home)/Library/Python/3.12/bin", "\(home)/Library/Python/3.13/bin", "/usr/bin"]
        let candidates = dirs.map { "\($0)/\(name)" }.filter { FileManager.default.isExecutableFile(atPath: $0) }
        // yt-dlp는 오래된 버전이면 유튜브를 열지 못하므로 여러 개가 깔려 있으면 가장 최신 것을 씀
        var found = name == "yt-dlp" ? newestYtdlp(candidates) : candidates.first
        if found == nil {
            // 마지막 수단: 로그인 셸의 PATH로 찾음
            let r = run("/bin/zsh", ["-lc", "command -v \(name)"], timeout: 5)
            let p = String(decoding: r.stdout, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
            if r.status == 0, FileManager.default.isExecutableFile(atPath: p) { found = p }
        }
        if let found {
            lock.lock()
            cache[name] = found
            lock.unlock()
        }
        return found
    }

    /// 버전 문자열(예: 2026.08.19)을 숫자 묶음으로 비교해 가장 새 것을 고름
    private static func newestYtdlp(_ paths: [String]) -> String? {
        guard paths.count > 1 else { return paths.first }
        func version(_ p: String) -> [Int] {
            let out = String(decoding: run(p, ["--version"], timeout: 15).stdout, as: UTF8.self)
            return out.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: ".").map { Int($0) ?? 0 }
        }
        return paths.map { ($0, version($0)) }.max { $0.1.lexicographicallyPrecedes($1.1) }?.0
    }

    struct Result {
        var status: Int32
        var stdout: Data
        var stderr: String
    }

    /// 끝날 때까지 기다림. 메인 스레드에서 부르지 말 것
    static func run(_ path: String, _ args: [String], timeout: TimeInterval) -> Result {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        var env = ProcessInfo.processInfo.environment
        env["PATH"] = "/opt/homebrew/bin:/usr/local/bin:" + (env["PATH"] ?? "/usr/bin:/bin")
        p.environment = env
        let out = Pipe()
        let err = Pipe()
        p.standardOutput = out
        p.standardError = err
        p.standardInput = FileHandle.nullDevice
        var outData = Data()
        var errData = Data()
        let group = DispatchGroup()
        group.enter()
        DispatchQueue.global().async {
            outData = out.fileHandleForReading.readDataToEndOfFile()
            group.leave()
        }
        group.enter()
        DispatchQueue.global().async {
            errData = err.fileHandleForReading.readDataToEndOfFile()
            group.leave()
        }
        do {
            try p.run()
        } catch {
            return Result(status: -1, stdout: Data(), stderr: error.localizedDescription)
        }
        if group.wait(timeout: .now() + timeout) == .timedOut {
            p.terminate()
            group.wait()
        }
        p.waitUntilExit()
        return Result(status: p.terminationStatus, stdout: outData, stderr: String(decoding: errData, as: UTF8.self))
    }
}
