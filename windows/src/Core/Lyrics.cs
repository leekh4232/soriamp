using System;
using System.Collections.Generic;
using System.Linq;

namespace SoriAmp.Core
{
    // 가사 한 줄. 시간이 없으면(일반 가사) Time은 null
    public sealed class LyricLine : IEquatable<LyricLine>
    {
        public double? Time;
        public string Text;

        public LyricLine(double? time, string text)
        {
            Time = time;
            Text = text;
        }

        public bool Equals(LyricLine o) => o != null && Time == o.Time && Text == o.Text;
        public override bool Equals(object obj) => Equals(obj as LyricLine);
        public override int GetHashCode() => (Text ?? "").GetHashCode() ^ Time.GetHashCode();
    }

    public sealed class Lyrics
    {
        public List<LyricLine> Lines;

        public Lyrics(IEnumerable<LyricLine> lines) { Lines = lines.ToList(); }

        // 시간에 맞춰 넘어가는 가사인지
        public bool IsSynced => Lines.Any(l => l.Time != null);

        // LRC 형식이면 시간을 읽고, 아니면 줄마다 나눈 일반 가사로 봄
        // [mm:ss.xx] 여러 개가 한 줄에 붙은 경우와 [offset:+/-ms] 태그를 처리함
        public static Lyrics Parse(string text)
        {
            var raw = text.Replace("\r\n", "\n").Replace("\r", "\n").Split('\n');
            double offset = 0;
            var timed = new List<LyricLine>();
            var plain = new List<LyricLine>();
            foreach (var line in raw)
            {
                var rest = Util.TrimWs(line);
                var times = new List<double>();
                bool isTag = false;
                int close;
                while (rest.StartsWith("[", StringComparison.Ordinal) && (close = rest.IndexOf(']')) >= 0)
                {
                    var inner = rest.Substring(1, close - 1);
                    var t = Timestamp(inner);
                    if (t != null)
                    {
                        times.Add(t.Value);
                    }
                    else if (inner.ToLowerInvariant().StartsWith("offset:", StringComparison.Ordinal))
                    {
                        offset = (Util.ParseDouble(Util.TrimWs(inner.Substring(7))) ?? 0) / 1000;
                        isTag = true;
                    }
                    else if (inner.Contains(":"))
                    {
                        isTag = true;  // [ar:가수] 같은 정보 태그는 가사가 아님
                    }
                    else
                    {
                        break;
                    }
                    rest = rest.Substring(close + 1);
                }
                var body = Util.TrimWs(rest);
                if (times.Count > 0)
                    timed.AddRange(times.Select(x => new LyricLine(x, body)));
                else if (!isTag)
                    plain.Add(new LyricLine(null, body));
            }
            if (timed.Count == 0)
            {
                // 앞뒤 빈 줄은 버림
                while (plain.Count > 0 && plain[0].Text.Length == 0) plain.RemoveAt(0);
                while (plain.Count > 0 && plain[plain.Count - 1].Text.Length == 0) plain.RemoveAt(plain.Count - 1);
                return new Lyrics(plain);
            }
            // offset이 양수면 가사를 앞당김(LRC 관례). 같은 시간이면 원래 순서를 지킴
            var shifted = timed.Select(l => new LyricLine(Math.Max(0, (l.Time ?? 0) - offset), l.Text));
            return new Lyrics(shifted.Select((l, i) => (l, i)).OrderBy(x => x.l.Time ?? 0).ThenBy(x => x.i).Select(x => x.l));
        }

        // "mm:ss", "mm:ss.xx", "mm:ss:xx"
        internal static double? Timestamp(string s)
        {
            var parts = s.Split(':');
            if (parts.Length != 2 && parts.Length != 3) return null;
            var m = Util.ParseInt(parts[0]);
            if (m == null || m < 0) return null;
            var secText = parts.Length == 3 ? parts[1] + "." + parts[2] : parts[1];
            var sec = Util.ParseDouble(secText);
            if (sec == null || sec < 0 || sec >= 60 || secText.Length == 0 || !char.IsDigit(secText[0])) return null;
            return m.Value * 60.0 + sec.Value;
        }

        // t초에 불러야 할 줄의 번호. 첫 줄 전이거나 일반 가사면 null
        public int? IndexAt(double t)
        {
            if (!IsSynced) return null;
            int? found = null;
            for (int i = 0; i < Lines.Count; i++)
            {
                if (!(Lines[i].Time is double lt)) continue;
                if (lt <= t + 0.05) found = i; else break;
            }
            return found;
        }
    }
}
