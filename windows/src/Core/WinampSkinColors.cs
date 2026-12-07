using System.Collections.Generic;
using System.Linq;

namespace SoriAmp.Core
{
    // 클래식 스킨(.wsz)에서 색 정보만 읽어 테마로 바꿈. 그림(BMP)은 쓰지 않음
    public static class WinampSkinColors
    {
        // pledit.txt의 [Text] 구역. 키는 소문자로 바꿔 돌려줌
        public static Dictionary<string, RGB> ParsePledit(string text)
        {
            var result = new Dictionary<string, RGB>();
            foreach (var raw in Util.SplitLines(text))
            {
                var line = Util.TrimWs(raw);
                int eq = line.IndexOf('=');
                if (line.StartsWith("[", System.StringComparison.Ordinal) || eq < 0) continue;
                var key = Util.TrimWs(line.Substring(0, eq)).ToLowerInvariant();
                var value = Util.TrimWs(line.Substring(eq + 1));
                if (RGB.ParseHex(value) is RGB c) result[key] = c;
            }
            return result;
        }

        // viscolor.txt: 한 줄에 "r,g,b, // 설명" 형식으로 24색
        public static List<RGB> ParseViscolor(string text)
        {
            var colors = new List<RGB>();
            foreach (var raw in Util.SplitLines(text))
            {
                int cut = raw.IndexOf("//", System.StringComparison.Ordinal);
                var body = cut >= 0 ? raw.Substring(0, cut) : raw;
                var nums = new List<int>();
                int i = 0;
                while (i < body.Length)
                {
                    if (!char.IsDigit(body[i])) { i++; continue; }
                    int start = i;
                    while (i < body.Length && char.IsDigit(body[i])) i++;
                    if (Util.ParseInt(body.Substring(start, i - start)) is int n) nums.Add(n);
                }
                if (nums.Count < 3) continue;
                colors.Add(RGB.FromBytes(nums[0], nums[1], nums[2]));
                if (colors.Count == 24) break;
            }
            return colors;
        }

        public static Theme Theme(string name, Theme baseTheme, string pledit, string viscolor)
        {
            var t = baseTheme.Clone();
            t.Name = name;
            t.InspiredBy = name;
            if (pledit != null)
            {
                var c = ParsePledit(pledit);
                if (c.TryGetValue("normal", out var v1)) { t.ListText = v1; t.DisplayText = v1; t.Accent = v1; }
                if (c.TryGetValue("current", out var v2)) t.ListCurrent = v2;
                if (c.TryGetValue("normalbg", out var v3)) { t.ListBackground = v3; t.Display = v3; }
                if (c.TryGetValue("selectedbg", out var v4)) t.ListSelected = v4;
                t.DisplayDim = t.DisplayText.Mixed(t.Display, 0.75);
            }
            if (viscolor != null)
            {
                // 24색을 다 적지 않은 스킨도 있어서 모자란 색은 기본 테마의 색으로 채움
                var v = ParseViscolor(viscolor);
                if (v.Count >= 2) t.Vis = v.Concat(baseTheme.Vis.Skip(v.Count)).ToArray();
            }
            return t;
        }
    }
}
