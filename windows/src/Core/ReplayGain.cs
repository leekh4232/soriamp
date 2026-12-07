using System;
using System.Collections.Generic;

namespace SoriAmp.Core
{
    public enum ReplayGainMode
    {
        Off,
        Track,
        Album,
    }

    public struct ReplayGainValues : IEquatable<ReplayGainValues>
    {
        public double? TrackGain;
        public double? AlbumGain;

        public ReplayGainValues(double? trackGain = null, double? albumGain = null)
        {
            TrackGain = trackGain;
            AlbumGain = albumGain;
        }

        public bool IsEmpty => TrackGain == null && AlbumGain == null;

        public bool Equals(ReplayGainValues o) => TrackGain == o.TrackGain && AlbumGain == o.AlbumGain;
        public override bool Equals(object obj) => obj is ReplayGainValues o && Equals(o);
        public override int GetHashCode() => TrackGain.GetHashCode() ^ (AlbumGain.GetHashCode() * 397);
        public static bool operator ==(ReplayGainValues a, ReplayGainValues b) => a.Equals(b);
        public static bool operator !=(ReplayGainValues a, ReplayGainValues b) => !a.Equals(b);
    }

    // 음량 평준화(ReplayGain). 태그에 적힌 값만 쓰고 곡을 따로 분석하지는 않음
    public static class ReplayGain
    {
        // 설정 파일에 적는 이름. Mac 판의 Mode 원시값과 같음
        public static string ToKey(this ReplayGainMode mode)
        {
            switch (mode)
            {
                case ReplayGainMode.Track: return "track";
                case ReplayGainMode.Album: return "album";
                default: return "off";
            }
        }

        public static ReplayGainMode? FromKey(string key)
        {
            switch (key)
            {
                case "off": return ReplayGainMode.Off;
                case "track": return ReplayGainMode.Track;
                case "album": return ReplayGainMode.Album;
                default: return null;
            }
        }

        // "-6.54 dB", "+1.2 dB", "−3,1 dB" 같은 값
        public static double? ParseGain(string s)
        {
            var t = Util.TrimWs(s).ToLowerInvariant();
            t = t.Replace("\u2212", "-").Replace(",", ".");
            if (t.EndsWith("db", StringComparison.Ordinal)) t = Util.TrimWs(t.Substring(0, t.Length - 2));
            var v = Util.ParseDouble(t);
            if (v == null || double.IsNaN(v.Value) || double.IsInfinity(v.Value) || Math.Abs(v.Value) >= 60) return null;
            return v;
        }

        // 태그 이름·값 목록에서 찾음. 이름은 대소문자를 가리지 않음
        public static ReplayGainValues Values(IDictionary<string, string> tags)
        {
            var v = new ReplayGainValues();
            foreach (var kv in tags)
            {
                switch (kv.Key.ToLowerInvariant())
                {
                    case "replaygain_track_gain": v.TrackGain = ParseGain(kv.Value); break;
                    case "replaygain_album_gain": v.AlbumGain = ParseGain(kv.Value); break;
                }
            }
            return v;
        }

        // 볼륨에 곱할 값. 음량을 줄이는 쪽으로만 적용해 클리핑이 생기지 않게 함
        // 앨범 값이 없으면 곡 값, 곡 값이 없으면 앨범 값을 씀
        public static double Factor(ReplayGainValues v, ReplayGainMode mode)
        {
            double? gain;
            switch (mode)
            {
                case ReplayGainMode.Track: gain = v.TrackGain ?? v.AlbumGain; break;
                case ReplayGainMode.Album: gain = v.AlbumGain ?? v.TrackGain; break;
                default: return 1;
            }
            if (gain == null) return 1;
            return Math.Pow(10, Math.Min(0, gain.Value) / 20);
        }
    }
}
