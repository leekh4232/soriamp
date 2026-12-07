using System;
using System.Runtime.InteropServices;

// Windows 오디오 장치(MMDevice)와 WASAPI COM 인터페이스 선언
// 메서드 순서가 곧 vtable 순서라서 쓰지 않는 메서드도 자리를 지켜 선언함
namespace SoriAmp.Interop
{
    enum EDataFlow { Render = 0, Capture = 1, All = 2 }
    enum ERole { Console = 0, Multimedia = 1, Communications = 2 }

    static class DeviceState
    {
        public const int Active = 0x1;
    }

    static class AudClnt
    {
        public const int ShareModeShared = 0;
        public const int ShareModeExclusive = 1;
        public const uint StreamFlagsEventCallback = 0x00040000;
        public const uint StreamFlagsNoPersist = 0x00080000;
        public const uint StreamFlagsSrcDefaultQuality = 0x08000000;
        public const uint StreamFlagsAutoConvertPcm = 0x80000000;
        public const int E_BufferSizeNotAligned = unchecked((int)0x88890019);
        public const int E_DeviceInvalidated = unchecked((int)0x88890004);
        public const int E_DeviceInUse = unchecked((int)0x8889000A);
        public const int E_ExclusiveModeNotAllowed = unchecked((int)0x8889000E);
        public const int E_UnsupportedFormat = unchecked((int)0x88890008);
        public const uint BufferFlagsSilent = 0x2;
    }

    [StructLayout(LayoutKind.Sequential)]
    struct PropertyKey
    {
        public Guid fmtid;
        public int pid;
        public PropertyKey(Guid g, int p) { fmtid = g; pid = p; }
    }

    // 64비트에서 24바이트. 값은 8바이트 자리부터 들어 있음
    [StructLayout(LayoutKind.Explicit)]
    struct PropVariant
    {
        [FieldOffset(0)] public ushort vt;
        [FieldOffset(8)] public long lVal;
        [FieldOffset(8)] public IntPtr ptr;
        [FieldOffset(8)] public int iVal;
        [FieldOffset(16)] public IntPtr pad;

        public const ushort VT_I8 = 20;
        public const ushort VT_UI8 = 21;
        public const ushort VT_UI4 = 19;
        public const ushort VT_LPWSTR = 31;
        public const ushort VT_VECTOR_LPWSTR = 0x1000 | 31;

        public static PropVariant FromLong(long v) => new PropVariant { vt = VT_I8, lVal = v };

        public string AsString()
        {
            if (vt == VT_LPWSTR) return Marshal.PtrToStringUni(ptr);
            return null;
        }

        [DllImport("ole32.dll")]
        public static extern int PropVariantClear(ref PropVariant pvar);
    }

    static class PKey
    {
        public static PropertyKey DeviceFriendlyName = new PropertyKey(new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"), 14);
    }

    [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
    class MMDeviceEnumeratorComObject { }

    [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMDeviceEnumerator
    {
        [PreserveSig] int EnumAudioEndpoints(EDataFlow dataFlow, int stateMask, out IMMDeviceCollection devices);
        [PreserveSig] int GetDefaultAudioEndpoint(EDataFlow dataFlow, ERole role, out IMMDevice endpoint);
        [PreserveSig] int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string id, out IMMDevice device);
        [PreserveSig] int RegisterEndpointNotificationCallback(IMMNotificationClient client);
        [PreserveSig] int UnregisterEndpointNotificationCallback(IMMNotificationClient client);
    }

    [ComImport, Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMDeviceCollection
    {
        [PreserveSig] int GetCount(out int count);
        [PreserveSig] int Item(int index, out IMMDevice device);
    }

    [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMDevice
    {
        [PreserveSig] int Activate(ref Guid iid, int clsCtx, IntPtr activationParams, [MarshalAs(UnmanagedType.IUnknown)] out object iface);
        [PreserveSig] int OpenPropertyStore(int access, out IPropertyStore store);
        [PreserveSig] int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
        [PreserveSig] int GetState(out int state);
    }

    [ComImport, Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IPropertyStore
    {
        [PreserveSig] int GetCount(out int count);
        [PreserveSig] int GetAt(int index, out PropertyKey key);
        [PreserveSig] int GetValue(ref PropertyKey key, out PropVariant value);
        [PreserveSig] int SetValue(ref PropertyKey key, ref PropVariant value);
        [PreserveSig] int Commit();
    }

    [ComImport, Guid("7991EEC9-7E89-4D85-8390-6C703CEC60C0"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMNotificationClient
    {
        void OnDeviceStateChanged([MarshalAs(UnmanagedType.LPWStr)] string id, int state);
        void OnDeviceAdded([MarshalAs(UnmanagedType.LPWStr)] string id);
        void OnDeviceRemoved([MarshalAs(UnmanagedType.LPWStr)] string id);
        void OnDefaultDeviceChanged(EDataFlow flow, ERole role, [MarshalAs(UnmanagedType.LPWStr)] string id);
        void OnPropertyValueChanged([MarshalAs(UnmanagedType.LPWStr)] string id, PropertyKey key);
    }

    [ComImport, Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IAudioClient
    {
        [PreserveSig] int Initialize(int shareMode, uint streamFlags, long bufferDuration, long periodicity, IntPtr format, IntPtr sessionGuid);
        [PreserveSig] int GetBufferSize(out uint frames);
        [PreserveSig] int GetStreamLatency(out long latency);
        [PreserveSig] int GetCurrentPadding(out uint padding);
        [PreserveSig] int IsFormatSupported(int shareMode, IntPtr format, out IntPtr closestMatch);
        [PreserveSig] int GetMixFormat(out IntPtr format);
        [PreserveSig] int GetDevicePeriod(out long defaultPeriod, out long minimumPeriod);
        [PreserveSig] int Start();
        [PreserveSig] int Stop();
        [PreserveSig] int Reset();
        [PreserveSig] int SetEventHandle(IntPtr handle);
        [PreserveSig] int GetService(ref Guid iid, [MarshalAs(UnmanagedType.IUnknown)] out object service);
    }

    [ComImport, Guid("F294ACFC-3146-4483-A7BF-ADDCA7C260E2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IAudioRenderClient
    {
        [PreserveSig] int GetBuffer(uint frames, out IntPtr data);
        [PreserveSig] int ReleaseBuffer(uint frames, uint flags);
    }

    // 문서에 없는 Windows 내부 인터페이스. 소리 설정 앱과 여러 오디오 도구가 기본 장치·장치 형식을 바꿀 때 씀(Windows 7 이후 같은 모양)
    [ComImport, Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9")]
    class PolicyConfigComObject { }

    [ComImport, Guid("f8679f50-850a-41cf-9c72-430f290290c8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IPolicyConfig
    {
        [PreserveSig] int GetMixFormat([MarshalAs(UnmanagedType.LPWStr)] string id, out IntPtr format);
        [PreserveSig] int GetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string id, int useDefault, out IntPtr format);
        [PreserveSig] int ResetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string id);
        [PreserveSig] int SetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string id, IntPtr endpointFormat, IntPtr mixFormat);
        [PreserveSig] int GetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string id, int useDefault, out long defaultPeriod, out long minPeriod);
        [PreserveSig] int SetProcessingPeriod([MarshalAs(UnmanagedType.LPWStr)] string id, ref long period);
        [PreserveSig] int GetShareMode([MarshalAs(UnmanagedType.LPWStr)] string id, IntPtr mode);
        [PreserveSig] int SetShareMode([MarshalAs(UnmanagedType.LPWStr)] string id, IntPtr mode);
        [PreserveSig] int GetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string id, int fxStore, ref PropertyKey key, out PropVariant value);
        [PreserveSig] int SetPropertyValue([MarshalAs(UnmanagedType.LPWStr)] string id, int fxStore, ref PropertyKey key, ref PropVariant value);
        [PreserveSig] int SetDefaultEndpoint([MarshalAs(UnmanagedType.LPWStr)] string id, ERole role);
        [PreserveSig] int SetEndpointVisibility([MarshalAs(UnmanagedType.LPWStr)] string id, int visible);
    }

    static class AudioIids
    {
        public static Guid IAudioClient = new Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2");
        public static Guid IAudioRenderClient = new Guid("F294ACFC-3146-4483-A7BF-ADDCA7C260E2");
        public const int ClsCtxAll = 23;
    }

    // WAVEFORMATEXTENSIBLE. 비관리 메모리에 써서 포인터로 넘김
    static class WaveFormat
    {
        public static readonly Guid SubtypePcm = new Guid("00000001-0000-0010-8000-00aa00389b71");
        public static readonly Guid SubtypeFloat = new Guid("00000003-0000-0010-8000-00aa00389b71");
        const ushort WAVE_FORMAT_EXTENSIBLE = 0xFFFE;

        public struct Info
        {
            public int SampleRate;
            public int Channels;
            public int ContainerBits;   // 한 샘플이 차지하는 비트(16, 24, 32)
            public int ValidBits;       // 실제 소리 비트(24비트 소리를 32비트 칸에 담을 수 있음)
            public bool IsFloat;
            public int ChannelMask;
            public int BlockAlign => Channels * ContainerBits / 8;
            public override string ToString() => $"{SampleRate}Hz {Channels}ch {(IsFloat ? "float" : "int")}{ValidBits}/{ContainerBits}";
        }

        public static IntPtr Alloc(Info f)
        {
            IntPtr p = Marshal.AllocCoTaskMem(40);
            int mask = f.ChannelMask != 0 ? f.ChannelMask : (f.Channels == 1 ? 0x4 : f.Channels == 2 ? 0x3 : (1 << f.Channels) - 1);
            Marshal.WriteInt16(p, 0, unchecked((short)WAVE_FORMAT_EXTENSIBLE));
            Marshal.WriteInt16(p, 2, (short)f.Channels);
            Marshal.WriteInt32(p, 4, f.SampleRate);
            Marshal.WriteInt32(p, 8, f.SampleRate * f.BlockAlign);
            Marshal.WriteInt16(p, 12, (short)f.BlockAlign);
            Marshal.WriteInt16(p, 14, (short)f.ContainerBits);
            Marshal.WriteInt16(p, 16, 22);
            Marshal.WriteInt16(p, 18, (short)f.ValidBits);
            Marshal.WriteInt32(p, 20, mask);
            byte[] g = (f.IsFloat ? SubtypeFloat : SubtypePcm).ToByteArray();
            Marshal.Copy(g, 0, p + 24, 16);
            return p;
        }

        public static Info Read(IntPtr p)
        {
            var f = new Info();
            ushort tag = (ushort)Marshal.ReadInt16(p, 0);
            f.Channels = Marshal.ReadInt16(p, 2);
            f.SampleRate = Marshal.ReadInt32(p, 4);
            f.ContainerBits = Marshal.ReadInt16(p, 14);
            f.ValidBits = f.ContainerBits;
            f.IsFloat = tag == 3;
            if (tag == WAVE_FORMAT_EXTENSIBLE)
            {
                int valid = Marshal.ReadInt16(p, 18);
                if (valid > 0) f.ValidBits = valid;
                f.ChannelMask = Marshal.ReadInt32(p, 20);
                byte[] g = new byte[16];
                Marshal.Copy(p + 24, g, 0, 16);
                f.IsFloat = new Guid(g) == SubtypeFloat;
            }
            return f;
        }

        public static byte[] Copy(IntPtr p)
        {
            int extra = Marshal.ReadInt16(p, 16);
            int size = 18 + Math.Max(0, extra);
            var b = new byte[size];
            Marshal.Copy(p, b, 0, size);
            return b;
        }

        public static IntPtr FromBytes(byte[] b)
        {
            IntPtr p = Marshal.AllocCoTaskMem(b.Length);
            Marshal.Copy(b, 0, p, b.Length);
            return p;
        }
    }

    static class Avrt
    {
        [DllImport("avrt.dll", CharSet = CharSet.Unicode)]
        public static extern IntPtr AvSetMmThreadCharacteristics(string taskName, ref int taskIndex);

        [DllImport("avrt.dll")]
        public static extern bool AvRevertMmThreadCharacteristics(IntPtr handle);
    }
}
