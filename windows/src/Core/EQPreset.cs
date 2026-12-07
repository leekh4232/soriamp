using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;

namespace SoriAmp.Core
{
    // 10밴드 EQ 설정. 값은 dB(-12 ~ +12)
    public sealed class EQPreset : IEquatable<EQPreset>
    {
        public static readonly IReadOnlyList<double> Frequencies = new double[] { 60, 170, 310, 600, 1000, 3000, 6000, 12000, 14000, 16000 };
        public static readonly IReadOnlyList<string> Labels = new[] { "60", "170", "310", "600", "1K", "3K", "6K", "12K", "14K", "16K" };
        public const double RangeMin = -12;
        public const double RangeMax = 12;

        public string Name;
        public double Preamp;
        public double[] Bands;

        public EQPreset(string name, double preamp = 0, IEnumerable<double> bands = null)
        {
            Name = name;
            Preamp = preamp;
            Bands = (bands ?? Enumerable.Empty<double>()).Concat(Enumerable.Repeat(0.0, 10)).Take(10).ToArray();
        }

        public EQPreset Clone() => new EQPreset(Name, Preamp, Bands);

        public static readonly EQPreset Flat = new EQPreset("평탄", bands: new double[10]);

        public static readonly IReadOnlyList<EQPreset> BuiltIns = new[]
        {
            new EQPreset("Classical", bands: new[] { 0, 0, 0, 0, 0, 0, -7.2, -7.2, -7.2, -9.6 }),
            new EQPreset("Club", bands: new[] { 0, 0, 8, 5.6, 5.6, 5.6, 3.2, 0, 0, 0 }),
            new EQPreset("Dance", bands: new[] { 9.6, 7.2, 2.4, 0, 0, -5.6, -7.2, -7.2, 0, 0 }),
            new EQPreset("Full Bass", bands: new[] { -8, 9.6, 9.6, 5.6, 1.6, -4, -8, -10.4, -11.2, -11.2 }),
            new EQPreset("Full Bass & Treble", bands: new[] { 7.2, 5.6, 0, -7.2, -4.8, 1.6, 8, 11.2, 12, 12 }),
            new EQPreset("Full Treble", bands: new[] { -9.6, -9.6, -9.6, -4, 2.4, 11.2, 12, 12, 12, 12 }),
            new EQPreset("Laptop Speakers / Headphone", bands: new[] { 4.8, 11.2, 5.6, -3.2, -2.4, 1.6, 4.8, 9.6, 12, 12 }),
            new EQPreset("Large Hall", bands: new[] { 10.4, 10.4, 5.6, 5.6, 0, -4.8, -4.8, -4.8, 0, 0 }),
            new EQPreset("Live", bands: new[] { -4.8, 0, 4, 5.6, 5.6, 5.6, 4, 2.4, 2.4, 2.4 }),
            new EQPreset("Party", bands: new[] { 7.2, 7.2, 0, 0, 0, 0, 0, 0, 7.2, 7.2 }),
            new EQPreset("Pop", bands: new[] { -1.6, 4.8, 7.2, 8, 5.6, 0, -2.4, -2.4, -1.6, -1.6 }),
            new EQPreset("Reggae", bands: new[] { 0, 0, 0, -5.6, 0, 6.4, 6.4, 0, 0, 0 }),
            new EQPreset("Rock", bands: new[] { 8, 4.8, -5.6, -8, -3.2, 4, 8.8, 11.2, 11.2, 11.2 }),
            new EQPreset("Ska", bands: new[] { -2.4, -4.8, -4, 0, 4, 5.6, 8.8, 9.6, 11.2, 9.6 }),
            new EQPreset("Soft", bands: new[] { 4.8, 1.6, 0, -2.4, 0, 4, 8, 9.6, 11.2, 12 }),
            new EQPreset("Soft Rock", bands: new[] { 4, 4, 2.4, 0, -4, -5.6, -3.2, 0, 2.4, 8.8 }),
            new EQPreset("Techno", bands: new[] { 8, 5.6, 0, -5.6, -4.8, 0, 8, 9.6, 9.6, 8.8 }),
        };

        // 가장 많이 올린 밴드만큼 전체를 낮추면 EQ 때문에 소리가 찌그러지지 않음
        public double HeadroomPreamp => -Math.Max(0, Bands.Length == 0 ? 0 : Bands.Max());

        // JSON 저장용. 키는 Mac 판(Swift Codable)과 같음
        public Dictionary<string, object> ToDict() => new Dictionary<string, object>
        {
            ["name"] = Name,
            ["preamp"] = Preamp,
            ["bands"] = Bands.ToArray(),
        };

        // 값이 빠졌거나 형식이 틀리면 FormatException
        public static EQPreset FromDict(IDictionary<string, object> d)
        {
            if (d == null || !d.TryGetValue("name", out var n) || !(n is string name)) throw new FormatException("EQ 값 없음: name");
            if (!d.TryGetValue("preamp", out var p) || !(Util.AsDouble(p) is double preamp)) throw new FormatException("EQ 값 없음: preamp");
            if (!d.TryGetValue("bands", out var b) || !(b is IEnumerable list) || b is string) throw new FormatException("EQ 값 없음: bands");
            var bands = new List<double>();
            foreach (var x in list) bands.Add(Util.AsDouble(x) ?? throw new FormatException("EQ 밴드 값이 숫자가 아님"));
            return new EQPreset(name, preamp, bands);
        }

        public bool Equals(EQPreset o) => o != null && Name == o.Name && Preamp == o.Preamp && Bands.SequenceEqual(o.Bands);
        public override bool Equals(object obj) => Equals(obj as EQPreset);
        public override int GetHashCode() => (Name ?? "").GetHashCode() ^ Preamp.GetHashCode();
    }

    // Winamp .eqf / winamp.q1 파일 형식
    // 값 0~63에서 0이 +12dB, 63이 -12dB
    public static class EQFFile
    {
        static readonly byte[] Header = System.Text.Encoding.ASCII.GetBytes("Winamp EQ library file v1.1")
            .Concat(new byte[] { 0x1A }).Concat(System.Text.Encoding.ASCII.GetBytes("!--")).ToArray();
        const int NameLength = 257;

        public static double DB(byte v) => 12 - Math.Min(v, (byte)63) * 24.0 / 63;

        public static byte Byte(double db) => (byte)Math.Max(0, Math.Min(63, Util.Round((12 - db) * 63 / 24)));

        public static List<EQPreset> Parse(byte[] b)
        {
            var result = new List<EQPreset>();
            if (b.Length < Header.Length) return result;
            for (int i = 0; i < Header.Length; i++) if (b[i] != Header[i]) return result;
            int pos = Header.Length;
            while (pos + NameLength + 11 <= b.Length)
            {
                var nameBytes = new byte[NameLength];
                Array.Copy(b, pos, nameBytes, 0, NameLength);
                var name = TextDecoding.DecodeLegacy(nameBytes);
                pos += NameLength;
                var bands = new double[10];
                for (int i = 0; i < 10; i++) bands[i] = DB(b[pos + i]);
                var preamp = DB(b[pos + 10]);
                pos += 11;
                result.Add(new EQPreset(name.Length == 0 ? "이름 없음" : name, preamp, bands));
            }
            return result;
        }

        public static byte[] Serialize(IEnumerable<EQPreset> presets)
        {
            var b = new List<byte>(Header);
            foreach (var p in presets)
            {
                var name = TextDecoding.Cp949.GetBytes(p.Name ?? "").Take(NameLength - 1).ToList();
                while (name.Count < NameLength) name.Add(0);
                b.AddRange(name);
                b.AddRange(p.Bands.Select(Byte));
                b.Add(Byte(p.Preamp));
            }
            return b.ToArray();
        }
    }
}
