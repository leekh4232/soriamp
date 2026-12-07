using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;

namespace SoriAmp.Core
{
    // Last.fm 기록 규칙과 요청 서명
    public static class Scrobble
    {
        // Last.fm 규칙: 30초보다 긴 곡을 절반 또는 4분 가운데 먼저 오는 만큼 들었을 때 기록함
        public static double? Threshold(double duration)
        {
            if (!(duration > 30)) return null;
            return Math.Min(duration / 2, 240);
        }

        public static bool ShouldScrobble(double duration, double played)
        {
            var t = Threshold(duration);
            return t != null && played >= t.Value;
        }

        // api_sig: 이름순으로 이름과 값을 이어 붙이고 비밀값을 더한 MD5. format·callback은 빼야 함
        public static string Signature(IDictionary<string, string> parameters, string secret)
        {
            var joined = string.Concat(parameters
                .Where(p => p.Key != "format" && p.Key != "callback")
                .OrderBy(p => p.Key, StringComparer.Ordinal)
                .Select(p => p.Key + p.Value)) + secret;
            using (var md5 = MD5.Create())
            {
                var hash = md5.ComputeHash(Encoding.UTF8.GetBytes(joined));
                return string.Concat(hash.Select(x => x.ToString("x2")));
            }
        }

        // 폼 본문(application/x-www-form-urlencoded). ASCII라서 문자열로 돌려줌
        public static string FormBody(IDictionary<string, string> parameters) =>
            string.Join("&", parameters.OrderBy(p => p.Key, StringComparer.Ordinal)
                .Select(p => Encode(p.Key) + "=" + Encode(p.Value)));

        // 영문자·숫자와 - . _ ~ 만 그대로 두고 나머지는 UTF-8 바이트마다 %XX로 바꿈
        static string Encode(string s)
        {
            var sb = new StringBuilder();
            foreach (var b in Encoding.UTF8.GetBytes(s))
            {
                char c = (char)b;
                bool keep = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')
                    || c == '-' || c == '.' || c == '_' || c == '~';
                if (keep) sb.Append(c); else sb.Append('%').Append(b.ToString("X2"));
            }
            return sb.ToString();
        }
    }
}
