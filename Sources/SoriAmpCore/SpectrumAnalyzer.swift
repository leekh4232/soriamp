import Accelerate
import Foundation

/// 시각화용 FFT. 소리 신호에는 손대지 않고 복사본만 분석함
public final class SpectrumAnalyzer {
    public let size: Int
    private let log2n: vDSP_Length
    private let setup: FFTSetup
    private var window: [Float]

    public init(size: Int = 1024) {
        precondition(size > 0 && size & (size - 1) == 0, "크기는 2의 거듭제곱")
        self.size = size
        log2n = vDSP_Length(log2(Double(size)))
        setup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2))!
        window = [Float](repeating: 0, count: size)
        vDSP_hann_window(&window, vDSP_Length(size), Int32(vDSP_HANN_NORM))
    }

    deinit {
        vDSP_destroy_fftsetup(setup)
    }

    /// 0 ~ 나이퀴스트 주파수의 크기 size/2개
    public func magnitudes(_ samples: [Float]) -> [Float] {
        let half = size / 2
        var input = [Float](repeating: 0, count: size)
        let n = min(size, samples.count)
        for i in 0..<n { input[i] = samples[i] * window[i] }
        var real = [Float](repeating: 0, count: half)
        var imag = [Float](repeating: 0, count: half)
        var mags = [Float](repeating: 0, count: half)
        real.withUnsafeMutableBufferPointer { rp in
            imag.withUnsafeMutableBufferPointer { ip in
                var split = DSPSplitComplex(realp: rp.baseAddress!, imagp: ip.baseAddress!)
                input.withUnsafeBufferPointer { inp in
                    inp.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: half) {
                        vDSP_ctoz($0, 2, &split, 1, vDSP_Length(half))
                    }
                }
                vDSP_fft_zrip(setup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
                vDSP_zvabs(&split, 1, &mags, 1, vDSP_Length(half))
            }
        }
        var scale = 1 / Float(size)
        vDSP_vsmul(mags, 1, &scale, &mags, 1, vDSP_Length(half))
        return mags
    }

    /// 50Hz~16kHz를 로그 간격 count개 막대로 나누고 0~1로 맞춤
    public func bands(_ samples: [Float], count: Int, sampleRate: Double) -> [Float] {
        let mags = magnitudes(samples)
        let binHz = sampleRate / Double(size)
        let lo = 50.0, hi = min(16000.0, sampleRate / 2)
        return (0..<count).map { b in
            let f0 = lo * pow(hi / lo, Double(b) / Double(count))
            let f1 = lo * pow(hi / lo, Double(b + 1) / Double(count))
            let i0 = max(1, Int(f0 / binHz))
            let i1 = max(i0 + 1, min(mags.count, Int(f1 / binHz) + 1))
            let peak = mags[i0..<i1].max() ?? 0
            let db = 20 * log10(Double(peak) + 1e-9)
            return Float(max(0, min(1, (db + 72) / 60)))
        }
    }
}
