using System;
using System.Runtime.InteropServices;

// Media Foundation 소스 리더: mp3·aac·m4a(alac)·flac·wav·wma를 Windows 내장 디코더로 풂
// IMFAttributes를 상속한 인터페이스는 부모 메서드 30개를 같은 순서로 다시 적어야 vtable이 맞음
// 부르지 않는 메서드는 이름만 자리를 채움
namespace SoriAmp.Interop
{
    static class MF
    {
        public const int Version = 0x00020070;
        public const uint FirstAudioStream = 0xFFFFFFFD;
        public const uint AllStreams = 0xFFFFFFFE;
        public const uint MediaSource = 0xFFFFFFFF;
        public const uint ReaderfEndOfStream = 0x2;
        public const uint ReaderfCurrentMediaTypeChanged = 0x20;

        public static readonly Guid MT_MAJOR_TYPE = new Guid("48eba18e-f8c9-4687-bf11-0a74c9f96a8f");
        public static readonly Guid MT_SUBTYPE = new Guid("f7e34c9a-42e8-4714-b74b-cb29d72c35e5");
        public static readonly Guid MT_AUDIO_SAMPLES_PER_SECOND = new Guid("5faeeae7-0290-4c31-9e8a-c534f68d9dba");
        public static readonly Guid MT_AUDIO_NUM_CHANNELS = new Guid("37e48bf5-645e-4c5b-89de-ada9e29b696a");
        public static readonly Guid MT_AUDIO_BITS_PER_SAMPLE = new Guid("f2deb57f-40fa-4764-aa33-ed4f2d1ff669");
        public static readonly Guid MT_AVG_BITRATE = new Guid("20332624-fb0d-4d9e-bd0d-cbf6786c102e");
        public static readonly Guid MT_AUDIO_AVG_BYTES_PER_SECOND = new Guid("1aab75c8-cfef-451c-ab95-ac034b8e1731");
        public static readonly Guid MediaTypeAudio = new Guid("73647561-0000-0010-8000-00AA00389B71");
        public static readonly Guid AudioFormatFloat = new Guid("00000003-0000-0010-8000-00AA00389B71");
        public static readonly Guid PD_DURATION = new Guid("6c990d33-bb8e-477a-8598-0d5d96fcd88a");

        [DllImport("mfplat.dll", PreserveSig = false)]
        public static extern void MFStartup(int version, int flags);

        [DllImport("mfplat.dll", PreserveSig = false)]
        public static extern void MFCreateMediaType(out IMFMediaType type);

        [DllImport("mfreadwrite.dll", PreserveSig = false)]
        public static extern void MFCreateSourceReaderFromURL([MarshalAs(UnmanagedType.LPWStr)] string url, IntPtr attributes,
                                                              out IMFSourceReader reader);

        static bool started;
        static readonly object startLock = new object();

        public static void EnsureStarted()
        {
            lock (startLock)
            {
                if (started) return;
                MFStartup(Version, 0);
                started = true;
            }
        }
    }

    [ComImport, Guid("70ae66f2-c809-4e4f-8915-bdcb406b7993"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFSourceReader
    {
        [PreserveSig] int GetStreamSelection(uint stream, out bool selected);
        [PreserveSig] int SetStreamSelection(uint stream, bool selected);
        [PreserveSig] int GetNativeMediaType(uint stream, uint index, out IMFMediaType type);
        [PreserveSig] int GetCurrentMediaType(uint stream, out IMFMediaType type);
        [PreserveSig] int SetCurrentMediaType(uint stream, IntPtr reserved, IMFMediaType type);
        [PreserveSig] int SetCurrentPosition(ref Guid timeFormat, ref PropVariant position);
        [PreserveSig] int ReadSample(uint stream, uint controlFlags, out uint actualStream, out uint streamFlags,
                                     out long timestamp, out IMFSample sample);
        [PreserveSig] int Flush(uint stream);
        [PreserveSig] int GetServiceForStream(uint stream, ref Guid service, ref Guid iid, out IntPtr obj);
        [PreserveSig] int GetPresentationAttribute(uint stream, ref Guid key, out PropVariant value);
    }

    [ComImport, Guid("44ae0fa8-ea31-4109-8d2e-4cae4997c555"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFMediaType
    {
        // IMFAttributes
        void GetItem();
        void GetItemType();
        void CompareItem();
        void Compare();
        [PreserveSig] int GetUINT32(ref Guid key, out int value);
        [PreserveSig] int GetUINT64(ref Guid key, out long value);
        void GetDouble();
        [PreserveSig] int GetGUID(ref Guid key, out Guid value);
        void GetStringLength();
        void GetString();
        void GetAllocatedString();
        void GetBlobSize();
        void GetBlob();
        void GetAllocatedBlob();
        void GetUnknown();
        void SetItem();
        void DeleteItem();
        void DeleteAllItems();
        [PreserveSig] int SetUINT32(ref Guid key, int value);
        void SetUINT64();
        void SetDouble();
        [PreserveSig] int SetGUID(ref Guid key, ref Guid value);
        void SetString();
        void SetBlob();
        void SetUnknown();
        void LockStore();
        void UnlockStore();
        void GetCount();
        void GetItemByIndex();
        void CopyAllItems();
        // IMFMediaType
        void GetMajorType();
        void IsCompressedFormat();
        void IsEqual();
        void GetRepresentation();
        void FreeRepresentation();
    }

    [ComImport, Guid("c40a00f2-b93a-4d80-ae8c-5a1c634f58e4"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFSample
    {
        // IMFAttributes
        void GetItem();
        void GetItemType();
        void CompareItem();
        void Compare();
        void GetUINT32();
        void GetUINT64();
        void GetDouble();
        void GetGUID();
        void GetStringLength();
        void GetString();
        void GetAllocatedString();
        void GetBlobSize();
        void GetBlob();
        void GetAllocatedBlob();
        void GetUnknown();
        void SetItem();
        void DeleteItem();
        void DeleteAllItems();
        void SetUINT32();
        void SetUINT64();
        void SetDouble();
        void SetGUID();
        void SetString();
        void SetBlob();
        void SetUnknown();
        void LockStore();
        void UnlockStore();
        void GetCount();
        void GetItemByIndex();
        void CopyAllItems();
        // IMFSample
        void GetSampleFlags();
        void SetSampleFlags();
        [PreserveSig] int GetSampleTime(out long time);
        void SetSampleTime();
        void GetSampleDuration();
        void SetSampleDuration();
        void GetBufferCount();
        void GetBufferByIndex();
        [PreserveSig] int ConvertToContiguousBuffer(out IMFMediaBuffer buffer);
        void AddBuffer();
        void RemoveBufferByIndex();
        void RemoveAllBuffers();
        void GetTotalLength();
        void CopyToBuffer();
    }

    [ComImport, Guid("045FA593-8799-42b8-BC8D-8968C6453507"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFMediaBuffer
    {
        [PreserveSig] int Lock(out IntPtr data, out int maxLength, out int currentLength);
        [PreserveSig] int Unlock();
        [PreserveSig] int GetCurrentLength(out int length);
        [PreserveSig] int SetCurrentLength(int length);
        [PreserveSig] int GetMaxLength(out int length);
    }
}
