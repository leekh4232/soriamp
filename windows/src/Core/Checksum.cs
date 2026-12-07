namespace SoriAmp.Core
{
    public static class Checksum
    {
        // "해시  파일이름" 줄에서 그 파일의 SHA-256 해시를 꺼냄. 한 줄짜리 체크섬 파일도 같은 형식
        // Windows용 deno는 PowerShell 목록 형식(Hash : 해시 / Path : C:\…\파일이름)으로 올라오므로 그것도 읽음
        public static string Expected(string sums, string name)
        {
            string listedHash = null;
            foreach (var line in Util.SplitLines(sums))
            {
                int colon = line.IndexOf(':');
                if (colon > 0)
                {
                    string key = line.Substring(0, colon).Trim();
                    string value = line.Substring(colon + 1).Trim();
                    if (key == "Hash" && value.Length == 64) listedHash = value.ToLowerInvariant();
                    else if (key == "Path" && listedHash != null)
                    {
                        string listed = value.Substring(System.Math.Max(value.LastIndexOf('\\'), value.LastIndexOf('/')) + 1);
                        if (listed == name) return listedHash;
                    }
                }
                if (line.Length == 0) continue;
                var parts = line.Split(new[] { ' ', '\t' }, System.StringSplitOptions.RemoveEmptyEntries);
                if (parts.Length < 2) continue;
                var file = parts[parts.Length - 1];
                if (file.StartsWith("*", System.StringComparison.Ordinal)) file = file.Substring(1);
                if (file == name && parts[0].Length == 64) return parts[0].ToLowerInvariant();
            }
            return null;
        }
    }
}
