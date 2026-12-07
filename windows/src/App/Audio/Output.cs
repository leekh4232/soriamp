using System;
using System.Runtime.InteropServices;
using System.Threading;
using SoriAmp.Interop;

namespace SoriAmp.Audio
{
    /// WASAPI 출력 스레드 하나. 장치·샘플레이트·공유/독점이 바뀌면 새로 만듦
    /// 공유 모드: 곡의 샘플레이트 그대로 float로 넘기고, 장치와 다르면 Windows가 변환함(AUTOCONVERTPCM)
    /// 독점 모드: 곡의 샘플레이트·장치가 받는 정수/실수 형식으로 바로 넘겨 Windows 오디오 엔진을 거치지 않음
    sealed class Output : IDisposable
    {
        readonly AudioEngine engine;
        readonly string deviceId;
        readonly int rate;
        readonly bool wantExclusive;
        Thread thread;
        volatile bool quit;
        volatile bool paused = true;
        readonly AutoResetEvent wake = new AutoResetEvent(false);

        public volatile bool Alive = true;
        public bool IsExclusive { get; private set; }

        public Output(AudioEngine engine, string deviceId, int rate, bool exclusive)
        {
            this.engine = engine;
            this.deviceId = deviceId;
            this.rate = rate;
            wantExclusive = exclusive;
        }

        public void Start()
        {
            thread = new Thread(Run) { IsBackground = true, Priority = ThreadPriority.Highest, Name = "SoriAmp 출력" };
            thread.SetApartmentState(ApartmentState.MTA);
            thread.Start();
        }

        public void SetPaused(bool p)
        {
            paused = p;
            wake.Set();
        }

        public void Flush(bool stop)
        {
            if (stop) paused = true;
            wake.Set();
        }

        public void Dispose()
        {
            quit = true;
            wake.Set();
            if (thread != null && thread != Thread.CurrentThread) thread.Join(2000);
            Alive = false;
        }

        IAudioClient client;
        IAudioRenderClient render;
        WaveFormat.Info format;
        uint bufferFrames;
        readonly AutoResetEvent audioEvent = new AutoResetEvent(false);

        void Run()
        {
            int task = 0;
            IntPtr avrt = IntPtr.Zero;
            try { avrt = Avrt.AvSetMmThreadCharacteristics("Pro Audio", ref task); } catch { }
            try
            {
                string error = Open();
                if (error != null)
                {
                    Alive = false;
                    engine.OutputFailed(this, error);
                    return;
                }
                Loop();
            }
            catch (Exception e)
            {
                Alive = false;
                engine.OutputFailed(this, "오디오 출력 오류: " + e.Message);
            }
            finally
            {
                try { client?.Stop(); } catch { }
                if (render != null) Marshal.ReleaseComObject(render);
                if (client != null) Marshal.ReleaseComObject(client);
                render = null;
                client = null;
                if (avrt != IntPtr.Zero) Avrt.AvRevertMmThreadCharacteristics(avrt);
            }
        }

        /// 장치를 엶. 실패하면 알릴 글을 돌려줌
        string Open()
        {
            if (wantExclusive)
            {
                string why = OpenExclusive();
                if (why == null) return null;
                // 독점으로 열지 못하면 알린 뒤 공유 모드로 재생함
                engine.ExclusiveFailed(why);
            }
            return OpenShared();
        }

        string OpenExclusive()
        {
            var f = OutputDevice.ExclusiveFormat(deviceId, rate, 2);
            if (f == null) return $"이 장치는 독점 모드에서 {rate / 1000.0:0.#}kHz를 지원하지 않아 공유 모드로 재생함";
            format = f.Value;
            for (int attempt = 0; attempt < 2; attempt++)
            {
                client = OutputDevice.Activate(deviceId);
                if (client == null) return "출력 장치를 열 수 없음";
                client.GetDevicePeriod(out long defPeriod, out _);
                long period = defPeriod;
                if (attempt == 1)
                    period = (long)(10000.0 * 1000 * bufferFrames / format.SampleRate + 0.5);
                IntPtr p = WaveFormat.Alloc(format);
                int hr;
                try
                {
                    hr = client.Initialize(AudClnt.ShareModeExclusive, AudClnt.StreamFlagsEventCallback, period, period, p, IntPtr.Zero);
                }
                finally { Marshal.FreeCoTaskMem(p); }
                if (hr == AudClnt.E_BufferSizeNotAligned && attempt == 0)
                {
                    // 장치가 원하는 버퍼 크기에 맞춰 다시 엶(문서에 적힌 방법)
                    client.GetBufferSize(out bufferFrames);
                    Marshal.ReleaseComObject(client);
                    client = null;
                    continue;
                }
                if (hr != 0)
                {
                    Marshal.ReleaseComObject(client);
                    client = null;
                    if (hr == AudClnt.E_DeviceInUse) return "다른 앱이 장치를 독점하고 있어 독점 모드를 쓸 수 없음";
                    if (hr == AudClnt.E_ExclusiveModeNotAllowed)
                        return "Windows 소리 설정에서 \"앱이 이 장치를 단독으로 제어하도록 허용\"이 꺼져 있어 독점 모드를 쓸 수 없음";
                    return $"독점 모드로 열 수 없음(0x{hr:X8})";
                }
                IsExclusive = true;
                return Finish();
            }
            return "독점 모드로 열 수 없음";
        }

        string OpenShared()
        {
            IsExclusive = false;
            format = new WaveFormat.Info { SampleRate = rate, Channels = 2, ContainerBits = 32, ValidBits = 32, IsFloat = true };
            client = OutputDevice.Activate(deviceId);
            if (client == null) return "오디오 출력 장치를 열 수 없음";
            IntPtr p = WaveFormat.Alloc(format);
            int hr;
            try
            {
                uint flags = AudClnt.StreamFlagsEventCallback | AudClnt.StreamFlagsAutoConvertPcm | AudClnt.StreamFlagsSrcDefaultQuality
                             | AudClnt.StreamFlagsNoPersist;
                hr = client.Initialize(AudClnt.ShareModeShared, flags, 600000, 0, p, IntPtr.Zero);
            }
            finally { Marshal.FreeCoTaskMem(p); }
            if (hr != 0) return $"오디오 출력 장치를 열 수 없음(0x{hr:X8})";
            return Finish();
        }

        string Finish()
        {
            if (client.SetEventHandle(audioEvent.SafeWaitHandle.DangerousGetHandle()) != 0) return "출력 장치를 열 수 없음";
            client.GetBufferSize(out bufferFrames);
            Guid iid = AudioIids.IAudioRenderClient;
            if (client.GetService(ref iid, out object o) != 0) return "출력 장치를 열 수 없음";
            render = (IAudioRenderClient)o;
            return null;
        }

        float[] mix = new float[0];

        void Loop()
        {
            bool running = false;
            long written = 0;
            int gen = engine.AckFlush();
            var handles = new WaitHandle[] { audioEvent, wake };
            while (!quit)
            {
                int which = WaitHandle.WaitAny(handles, 100);
                if (quit) break;
                if (engine.FlushPending)
                {
                    if (running) { client.Stop(); running = false; }
                    client.Reset();
                    written = 0;
                    gen = engine.AckFlush();
                }
                if (paused)
                {
                    if (running) { client.Stop(); running = false; }
                    continue;
                }
                if (!running)
                {
                    // 시작 전에 버퍼를 채워 둬야 첫 소리가 끊기지 않음
                    int hrPad = client.GetCurrentPadding(out uint pad0);
                    if (hrPad == AudClnt.E_DeviceInvalidated) { Lost(); return; }
                    uint free0 = IsExclusive ? bufferFrames : bufferFrames - pad0;
                    if (free0 > 0 && !Write(free0, ref written)) return;
                    int hr = client.Start();
                    if (hr == AudClnt.E_DeviceInvalidated) { Lost(); return; }
                    running = true;
                    continue;
                }
                if (which != 0) continue;
                int hr2 = client.GetCurrentPadding(out uint padding);
                if (hr2 == AudClnt.E_DeviceInvalidated) { Lost(); return; }
                uint free = IsExclusive ? bufferFrames : bufferFrames - padding;
                if (free > 0 && !Write(free, ref written)) return;
                if (client.GetCurrentPadding(out uint after) == 0)
                    engine.Played(written - after, gen);
            }
        }

        void Lost()
        {
            Alive = false;
            engine.OutputFailed(this, null);
        }

        bool Write(uint frames, ref long written)
        {
            int hr = render.GetBuffer(frames, out IntPtr data);
            if (hr == AudClnt.E_DeviceInvalidated) { Lost(); return false; }
            if (hr != 0) return true;
            int n = (int)frames;
            if (mix.Length < n * 2) mix = new float[n * 2];
            engine.Fill(mix, n);
            Convert(mix, n, data);
            render.ReleaseBuffer(frames, 0);
            written += frames;
            return true;
        }

        byte[] bytes = new byte[0];

        /// 스테레오 float를 장치 형식으로. 장치 채널이 더 많으면 앞 두 채널에 넣고 나머지는 무음
        void Convert(float[] src, int frames, IntPtr dst)
        {
            int ch = format.Channels;
            if (format.IsFloat && ch == 2)
            {
                Marshal.Copy(src, 0, dst, frames * 2);
                return;
            }
            int bps = format.ContainerBits / 8;
            int size = frames * ch * bps;
            if (bytes.Length < size) bytes = new byte[size];
            else Array.Clear(bytes, 0, size);
            int o = 0;
            for (int i = 0; i < frames; i++)
            {
                for (int c = 0; c < ch; c++)
                {
                    float v = ch == 1 ? (src[2 * i] + src[2 * i + 1]) * 0.5f : (c < 2 ? src[2 * i + c] : 0f);
                    WriteSample(v, o);
                    o += bps;
                }
            }
            Marshal.Copy(bytes, 0, dst, size);
        }

        void WriteSample(float v, int o)
        {
            if (format.IsFloat)
            {
                byte[] b = BitConverter.GetBytes(v);
                Buffer.BlockCopy(b, 0, bytes, o, 4);
                return;
            }
            // 정수 PCM에서 온 소리는 2^(비트-1)을 곱하면 원래 값이 그대로 나옴(볼륨 100%일 때 비트 단위로 같음)
            int valid = format.ValidBits;
            double scale = valid == 16 ? 32768.0 : valid == 24 ? 8388608.0 : 2147483648.0;
            double max = scale - 1;
            double x = Math.Round(v * scale);
            if (x > max) x = max;
            if (x < -scale) x = -scale;
            long s = (long)x;
            if (format.ContainerBits == 32 && valid == 24) s <<= 8;
            int bps = format.ContainerBits / 8;
            for (int k = 0; k < bps; k++) bytes[o + k] = (byte)(s >> (8 * k));
        }
    }
}
