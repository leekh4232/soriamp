import CoreAudio
import Foundation

/// 기본 출력 장치의 샘플레이트 조절
/// 장치 샘플레이트를 곡과 같게 맞추면 macOS가 중간에서 리샘플링하지 않아 원음이 그대로 나감
enum OutputDevice {
    /// 앱이 처음 바꾸기 전의 값. 종료할 때 되돌림
    private(set) static var originalRate: Double?
    private static var originalDevice: AudioDeviceID?

    static var defaultDevice: AudioDeviceID? {
        var id = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        var addr = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultOutputDevice,
                                              mScope: kAudioObjectPropertyScopeGlobal,
                                              mElement: kAudioObjectPropertyElementMain)
        let st = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size, &id)
        return st == noErr && id != 0 ? id : nil
    }

    static var deviceName: String {
        guard let dev = defaultDevice else { return "알 수 없음" }
        var name: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        var addr = AudioObjectPropertyAddress(mSelector: kAudioObjectPropertyName,
                                              mScope: kAudioObjectPropertyScopeGlobal,
                                              mElement: kAudioObjectPropertyElementMain)
        guard AudioObjectGetPropertyData(dev, &addr, 0, nil, &size, &name) == noErr, let n = name else {
            return "알 수 없음"
        }
        return n.takeRetainedValue() as String
    }

    static var currentRate: Double {
        guard let dev = defaultDevice else { return 0 }
        var rate = Float64(0)
        var size = UInt32(MemoryLayout<Float64>.size)
        var addr = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyNominalSampleRate,
                                              mScope: kAudioObjectPropertyScopeGlobal,
                                              mElement: kAudioObjectPropertyElementMain)
        return AudioObjectGetPropertyData(dev, &addr, 0, nil, &size, &rate) == noErr ? rate : 0
    }

    static var availableRates: [AudioValueRange] {
        guard let dev = defaultDevice else { return [] }
        var addr = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyAvailableNominalSampleRates,
                                              mScope: kAudioObjectPropertyScopeGlobal,
                                              mElement: kAudioObjectPropertyElementMain)
        var size = UInt32(0)
        guard AudioObjectGetPropertyDataSize(dev, &addr, 0, nil, &size) == noErr, size > 0 else { return [] }
        var ranges = [AudioValueRange](repeating: AudioValueRange(), count: Int(size) / MemoryLayout<AudioValueRange>.size)
        guard AudioObjectGetPropertyData(dev, &addr, 0, nil, &size, &ranges) == noErr else { return [] }
        return ranges
    }

    static func supports(_ rate: Double) -> Bool {
        availableRates.contains { rate >= $0.mMinimum - 0.5 && rate <= $0.mMaximum + 0.5 }
    }

    /// 장치가 지원하는 값일 때만 바꿈. 바꿨거나 이미 같으면 true
    @discardableResult
    static func setRate(_ rate: Double) -> Bool {
        guard let dev = defaultDevice, rate > 0 else { return false }
        let now = currentRate
        if abs(now - rate) < 0.5 { return true }
        guard supports(rate) else { return false }
        if originalRate == nil || originalDevice != dev {
            originalRate = now
            originalDevice = dev
        }
        var r = Float64(rate)
        var addr = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyNominalSampleRate,
                                              mScope: kAudioObjectPropertyScopeGlobal,
                                              mElement: kAudioObjectPropertyElementMain)
        let st = AudioObjectSetPropertyData(dev, &addr, 0, nil, UInt32(MemoryLayout<Float64>.size), &r)
        guard st == noErr else { return false }
        // 장치가 실제로 바뀔 때까지 잠깐 기다림(대개 수십 ms)
        for _ in 0..<40 where abs(currentRate - rate) >= 0.5 { usleep(10_000) }
        return abs(currentRate - rate) < 0.5
    }

    static func restoreOriginal() {
        guard let r = originalRate, let dev = originalDevice, dev == defaultDevice else { return }
        setRate(r)
        originalRate = nil
    }
}
