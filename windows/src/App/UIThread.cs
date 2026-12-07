using System;
using System.Threading;

namespace SoriAmp
{
    /// 백그라운드 스레드에서 화면 스레드로 일을 넘김
    static class UIThread
    {
        static SynchronizationContext context;

        /// 화면 스레드에서 한 번 부름(창을 만든 뒤)
        public static void Init() => context = SynchronizationContext.Current;

        public static void Post(Action a)
        {
            var c = context;
            if (c == null) { a(); return; }
            c.Post(_ =>
            {
                try { a(); }
                catch (Exception e) { System.Diagnostics.Debug.WriteLine(e); }
            }, null);
        }
    }
}
