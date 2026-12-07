using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;
using System.Web.Script.Serialization;

namespace SoriAmp
{
    /// Mac판의 UserDefaults 자리. %APPDATA%\SoriAmp\settings.json 한 파일에 키-값으로 저장함
    /// 값을 바꾸면 0.5초 뒤 한 번에 씀(볼륨을 끌 때처럼 자주 바뀌어도 파일을 매번 쓰지 않게)
    static class Settings
    {
        static readonly object sync = new object();
        static Dictionary<string, object> values;
        static Timer saveTimer;

        public static string Directory
        {
            get
            {
                string d = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SoriAmp");
                System.IO.Directory.CreateDirectory(d);
                return d;
            }
        }

        static string FilePath => Path.Combine(Directory, "settings.json");

        public static JavaScriptSerializer Json() => new JavaScriptSerializer { MaxJsonLength = int.MaxValue, RecursionLimit = 256 };

        static Dictionary<string, object> Values
        {
            get
            {
                if (values != null) return values;
                values = new Dictionary<string, object>();
                try
                {
                    if (File.Exists(FilePath))
                    {
                        var d = Json().DeserializeObject(File.ReadAllText(FilePath, Encoding.UTF8)) as Dictionary<string, object>;
                        if (d != null) values = d;
                    }
                }
                catch { }
                return values;
            }
        }

        public static bool Has(string key)
        {
            lock (sync) return Values.ContainsKey(key);
        }

        public static object Get(string key)
        {
            lock (sync) return Values.TryGetValue(key, out object v) ? v : null;
        }

        public static void Set(string key, object value)
        {
            lock (sync)
            {
                if (value == null) Values.Remove(key);
                else Values[key] = value;
                if (saveTimer == null) saveTimer = new Timer(_ => Save(), null, Timeout.Infinite, Timeout.Infinite);
                saveTimer.Change(500, Timeout.Infinite);
            }
        }

        public static void Remove(string key) => Set(key, null);

        public static void Save()
        {
            string text;
            lock (sync) text = Json().Serialize(Values);
            try
            {
                string tmp = FilePath + ".tmp";
                File.WriteAllText(tmp, text, new UTF8Encoding(false));
                if (File.Exists(FilePath)) File.Replace(tmp, FilePath, null);
                else File.Move(tmp, FilePath);
            }
            catch { }
        }

        public static double ToDouble(object v, double fallback = 0)
        {
            switch (v)
            {
                case null: return fallback;
                case double d: return d;
                case int i: return i;
                case long l: return l;
                case decimal m: return (double)m;
                case float f: return f;
                case string s: return double.TryParse(s, NumberStyles.Float, CultureInfo.InvariantCulture, out double r) ? r : fallback;
                default: return fallback;
            }
        }

        public static double GetDouble(string key, double fallback = 0) => Has(key) ? ToDouble(Get(key), fallback) : fallback;
        public static int GetInt(string key, int fallback = 0) => Has(key) ? (int)Math.Round(ToDouble(Get(key), fallback)) : fallback;
        public static bool GetBool(string key, bool fallback = false) => Get(key) is bool b ? b : fallback;
        public static string GetString(string key) => Get(key) as string;

        public static DateTime? GetDate(string key)
        {
            var s = GetString(key);
            if (s != null && DateTime.TryParse(s, CultureInfo.InvariantCulture, DateTimeStyles.RoundtripKind, out DateTime d)) return d;
            return null;
        }

        public static void SetDate(string key, DateTime d) => Set(key, d.ToString("o", CultureInfo.InvariantCulture));

        public static double[] GetDoubles(string key)
        {
            if (!(Get(key) is IEnumerable e) || Get(key) is string) return null;
            return e.Cast<object>().Select(o => ToDouble(o)).ToArray();
        }

        public static string[] GetStrings(string key)
        {
            if (!(Get(key) is IEnumerable e) || Get(key) is string) return null;
            return e.Cast<object>().Select(o => o?.ToString()).Where(s => s != null).ToArray();
        }
    }
}
