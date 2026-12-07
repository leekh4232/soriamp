using System;
using System.Collections.Generic;
using System.Linq;

namespace SoriAmp.Core
{
    public static class AppVersion
    {
        // "v0.2.10" → [0, 2, 10]. 숫자가 아닌 꼬리(-beta 등)는 버림
        public static List<int> Parts(string s)
        {
            var trimmed = s.StartsWith("v", StringComparison.Ordinal) || s.StartsWith("V", StringComparison.Ordinal) ? s.Substring(1) : s;
            return trimmed.Split(new[] { '.' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(p => Util.ParseInt(new string(p.TakeWhile(char.IsDigit).ToArray())) ?? 0)
                .ToList();
        }

        // a가 b보다 새 버전인지(0.2 와 0.2.0 은 같음)
        public static bool IsNewer(string a, string than)
        {
            var x = Parts(a);
            var y = Parts(than);
            int n = Math.Max(x.Count, y.Count);
            while (x.Count < n) x.Add(0);
            while (y.Count < n) y.Add(0);
            for (int i = 0; i < n; i++)
            {
                if (y[i] != x[i]) return y[i] < x[i];
            }
            return false;
        }
    }
}
