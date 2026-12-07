using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;

namespace SoriAmp.Core
{
    // Swift 표준 라이브러리 동작을 맞추려고 쓰는 작은 도구 모음
    internal static class Util
    {
        // Swift CharacterSet.whitespaces: 공백 문자(Zs)와 탭. 줄바꿈은 포함하지 않음
        public static bool IsWs(char c) => c == '\t' || char.GetUnicodeCategory(c) == UnicodeCategory.SpaceSeparator;

        public static bool IsNewline(char c) =>
            c == '\n' || c == '\r' || c == '\u000B' || c == '\u000C' || c == '\u0085' || c == '\u2028' || c == '\u2029';

        public static string TrimWs(string s)
        {
            int a = 0, b = s.Length;
            while (a < b && IsWs(s[a])) a++;
            while (b > a && IsWs(s[b - 1])) b--;
            return s.Substring(a, b - a);
        }

        // components(separatedBy: .newlines)와 같음. "\r\n"은 빈 줄 하나를 사이에 둔 두 줄로 나뉨
        public static string[] SplitLines(string s)
        {
            var result = new List<string>();
            int start = 0;
            for (int i = 0; i < s.Length; i++)
            {
                if (!IsNewline(s[i])) continue;
                result.Add(s.Substring(start, i - start));
                start = i + 1;
            }
            result.Add(s.Substring(start));
            return result.ToArray();
        }

        // Swift Int(String): 부호 하나와 ASCII 숫자만 받음. 공백·넘침은 실패
        public static int? ParseInt(string s)
        {
            if (string.IsNullOrEmpty(s)) return null;
            int i = 0;
            if (s[0] == '+' || s[0] == '-') i = 1;
            if (i >= s.Length) return null;
            for (int j = i; j < s.Length; j++) if (s[j] < '0' || s[j] > '9') return null;
            return int.TryParse(s, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out var v) ? v : (int?)null;
        }

        // Swift Double(String). 사용자 PC가 한국어 로캘이어도 소수점은 항상 '.'
        public static double? ParseDouble(string s)
        {
            if (string.IsNullOrEmpty(s) || Util.IsWs(s[0]) || Util.IsWs(s[s.Length - 1])) return null;
            const NumberStyles st = NumberStyles.AllowLeadingSign | NumberStyles.AllowDecimalPoint | NumberStyles.AllowExponent;
            return double.TryParse(s, st, CultureInfo.InvariantCulture, out var v) ? v : (double?)null;
        }

        // Swift rounded()는 .5를 0에서 먼 쪽으로 올림
        public static double Round(double v) => Math.Round(v, MidpointRounding.AwayFromZero);

        // JSON에서 온 숫자(int·long·decimal·double)를 double로
        public static double? AsDouble(object o)
        {
            switch (o)
            {
                case int i: return i;
                case long l: return l;
                case decimal m: return (double)m;
                case double d: return d;
                case float f: return f;
                default: return null;
            }
        }

        // 마지막 경로 조각. '\'와 '/'를 모두 구분자로 보고 끝의 구분자는 무시함
        public static string LastPathComponent(string path)
        {
            if (string.IsNullOrEmpty(path)) return "";
            var p = path.TrimEnd('\\', '/');
            if (p.Length == 0) return path.Substring(0, 1);
            int i = p.LastIndexOfAny(new[] { '\\', '/' });
            return i < 0 ? p : p.Substring(i + 1);
        }

        // 파일 이름의 확장자 위치. 맨 앞 점(.hidden)은 확장자로 보지 않음
        public static int ExtensionDot(string name)
        {
            int i = name.LastIndexOf('.');
            return i > 0 && i < name.Length - 1 ? i : -1;
        }

        // 같은 폴더의 임시 파일에 쓴 뒤 바꿔치기해서, 쓰다가 멈춰도 원본이 깨지지 않게 함
        public static void WriteAtomic(string path, byte[] bytes)
        {
            var full = Path.GetFullPath(path);
            var dir = Path.GetDirectoryName(full);
            var temp = Path.Combine(dir, "." + Path.GetFileName(full) + "." + Guid.NewGuid().ToString("N") + ".tmp");
            File.WriteAllBytes(temp, bytes);
            try
            {
                if (File.Exists(full))
                {
                    try { File.Replace(temp, full, null, true); }
                    catch (Exception e) when (e is IOException || e is PlatformNotSupportedException || e is UnauthorizedAccessException)
                    {
                        // 네트워크 드라이브처럼 Replace를 못 하는 곳은 덮어쓰기로 대신함
                        File.Copy(temp, full, true);
                        File.Delete(temp);
                    }
                }
                else
                {
                    File.Move(temp, full);
                }
            }
            catch
            {
                try { if (File.Exists(temp)) File.Delete(temp); } catch { }
                throw;
            }
        }
    }
}
