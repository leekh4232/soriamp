using System;

namespace SoriAmp.Core
{
    // 시각화용 FFT. 소리 신호에는 손대지 않고 복사본만 분석함
    // 결과 크기는 Mac 판(vDSP)과 같게 맞춤: 1번 칸부터는 2|X_k|/N,
    // 0번 칸은 vDSP처럼 직류(DC)와 나이퀴스트 성분을 함께 담음
    // UI 스레드에서 초당 30번쯤 부르므로 작업 버퍼는 한 번만 만듦. 여러 스레드에서 동시에 부르면 안 됨
    public sealed class SpectrumAnalyzer
    {
        public readonly int Size;
        readonly float[] window;
        readonly int[] bitReverse;
        readonly double[] cos;
        readonly double[] sin;
        readonly double[] re;
        readonly double[] im;

        public SpectrumAnalyzer(int size = 1024)
        {
            if (size <= 1 || (size & (size - 1)) != 0) throw new ArgumentException("크기는 2의 거듭제곱", nameof(size));
            Size = size;
            // vDSP_HANN_NORM과 같은 한 창: 분모가 N
            window = new float[size];
            for (int n = 0; n < size; n++) window[n] = (float)(0.5 * (1 - Math.Cos(2 * Math.PI * n / size)));
            int bits = 0;
            while ((1 << bits) < size) bits++;
            bitReverse = new int[size];
            for (int i = 0; i < size; i++)
            {
                int r = 0;
                for (int b = 0; b < bits; b++) if ((i & (1 << b)) != 0) r |= 1 << (bits - 1 - b);
                bitReverse[i] = r;
            }
            cos = new double[size / 2];
            sin = new double[size / 2];
            for (int k = 0; k < size / 2; k++)
            {
                cos[k] = Math.Cos(2 * Math.PI * k / size);
                sin[k] = -Math.Sin(2 * Math.PI * k / size);
            }
            re = new double[size];
            im = new double[size];
        }

        // 0 ~ 나이퀴스트 주파수의 크기 Size/2개
        public float[] Magnitudes(float[] samples)
        {
            int half = Size / 2;
            int n = Math.Min(Size, samples.Length);
            for (int i = 0; i < Size; i++)
            {
                re[bitReverse[i]] = i < n ? samples[i] * window[i] : 0;
                im[i] = 0;
            }
            // 반복형 radix-2 FFT
            for (int len = 2; len <= Size; len <<= 1)
            {
                int step = Size / len;
                int h = len / 2;
                for (int start = 0; start < Size; start += len)
                {
                    for (int k = 0; k < h; k++)
                    {
                        double wr = cos[k * step], wi = sin[k * step];
                        int a = start + k, b = a + h;
                        double tr = re[b] * wr - im[b] * wi;
                        double ti = re[b] * wi + im[b] * wr;
                        re[b] = re[a] - tr;
                        im[b] = im[a] - ti;
                        re[a] += tr;
                        im[a] += ti;
                    }
                }
            }
            var mags = new float[half];
            double scale = 2.0 / Size;
            mags[0] = (float)(Math.Sqrt(re[0] * re[0] + re[half] * re[half]) * scale);
            for (int k = 1; k < half; k++) mags[k] = (float)(Math.Sqrt(re[k] * re[k] + im[k] * im[k]) * scale);
            return mags;
        }

        // 50Hz~16kHz를 로그 간격 count개 막대로 나누고 0~1로 맞춤
        public float[] Bands(float[] samples, int count, double sampleRate)
        {
            var mags = Magnitudes(samples);
            double binHz = sampleRate / Size;
            double lo = 50.0, hi = Math.Min(16000.0, sampleRate / 2);
            var result = new float[count];
            for (int b = 0; b < count; b++)
            {
                double f0 = lo * Math.Pow(hi / lo, (double)b / count);
                double f1 = lo * Math.Pow(hi / lo, (double)(b + 1) / count);
                int i0 = Math.Max(1, (int)(f0 / binHz));
                int i1 = Math.Max(i0 + 1, Math.Min(mags.Length, (int)(f1 / binHz) + 1));
                float peak = 0;
                for (int i = i0; i < Math.Min(i1, mags.Length); i++) peak = Math.Max(peak, mags[i]);
                double db = 20 * Math.Log10(peak + 1e-9);
                result[b] = (float)Math.Max(0, Math.Min(1, (db + 72) / 60));
            }
            return result;
        }
    }
}
