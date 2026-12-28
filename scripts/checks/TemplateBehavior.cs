using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

namespace TEST_NAMESPACE
{
    public static class DebugLogger
    {
        public static readonly ConcurrentQueue<string> Warnings = new ConcurrentQueue<string>();
        public static void Warn(string message) { Warnings.Enqueue(message); }
        public static void LogScreenReader(string text) { }
    }
    public static class ScreenReader
    {
        public static readonly List<string> Messages = new List<string>();
        public static void Say(string text, bool interrupt = true) { Messages.Add(text); }
    }
    public static class TemplateBehavior
    {
        private static void Require(bool value, string message)
        {
            if (!value) throw new InvalidOperationException(message);
        }
        public static void Run()
        {
            Loc.Initialize();
            Require(Loc.Get("inventory_empty") == "物品栏为空。", "Chinese fallback");
            Require(Loc.Get("unknown_internal_key") == Loc.Get("item_text_unavailable"), "No raw key");
            Require(Loc.Get("inventory_empty", (object[])null) == Loc.Get("item_text_unavailable"), "Invalid arguments");
            var flags = System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Static;
            var chinese = (Dictionary<string,string>)typeof(Loc).GetField("Chinese",flags).GetValue(null);
            var english = (Dictionary<string,string>)typeof(Loc).GetField("English",flags).GetValue(null);
            Require(chinese.Keys.OrderBy(x=>x).SequenceEqual(english.Keys.OrderBy(x=>x)), "Locale keys");
            chinese["temporary_bad_format"] = "{0}";
            Require(Loc.Get("temporary_bad_format", new object[0]) == Loc.Get("item_text_unavailable"), "Format fallback");
            chinese.Remove("temporary_bad_format");

            var selection = new FocusHandler.Selection { PageId="page", ItemId="one", Text="同名" };
            int reads = 0; bool fail = false;
            var handler = new FocusHandler(() => { reads++; if(fail) throw new Exception("fixture"); return selection; });
            ScreenReader.Messages.Clear();
            handler.OnOpen();
            handler.OnSelectionChanged();
            Require(ScreenReader.Messages.Count == 1, "Unchanged identity");
            selection.ItemId="two"; handler.OnSelectionChanged();
            Require(ScreenReader.Messages.Count == 2, "Different same-name items");
            selection.Text="当前值 2"; handler.OnCurrentStateChanged();
            selection.Text="当前值 3"; handler.RepeatCurrent();
            Require(ScreenReader.Messages.Last() == "当前值 3" && reads == 5, "Fresh repeat");
            selection=null; handler.OnCurrentStateChanged(); handler.OnSelectionChanged();
            Require(ScreenReader.Messages.Count == 5 && ScreenReader.Messages.Last() == Loc.Get("item_text_unavailable"), "No stale fallback");
            handler.RepeatCurrent();
            Require(ScreenReader.Messages.Count == 6, "Explicit missing repeat");
            handler.OnClose(); handler.RepeatCurrent();
            Require(ScreenReader.Messages.Count == 6, "Closed page");
            fail=true; handler.OnOpen(); handler.RepeatCurrent();
            Require(ScreenReader.Messages.Count == 7, "Failed read closes only handler");

            using (var ready = new ManualResetEventSlim(false))
            {
                var calls = new ConcurrentQueue<string>();
                var owners = new ConcurrentQueue<int>();
                Action<string> record = s => { owners.Enqueue(Thread.CurrentThread.ManagedThreadId); calls.Enqueue(s); };
                var queue = new SpeechQueue(() => { record("init"); if(!ready.Wait(5000)) throw new Exception("timeout"); },
                    (text,interrupt) => record(text), () => record("stop"), () => record("shutdown"));
                try
                {
                    queue.Say("old one",false); queue.Say("old two",false);
                    queue.Stop(); queue.Say("fresh",false); ready.Set();
                    Require(SpinWait.SpinUntil(() => calls.Contains("fresh"),2000), "Queue output");
                }
                finally { ready.Set(); queue.Shutdown(); }
                Require(!calls.Contains("old one") && !calls.Contains("old two"), "Stop drops stale application messages");
                Require(!queue.IsAlive && calls.Last() == "shutdown", "Owner shutdown");
                Require(owners.Distinct().Count() == 1 && owners.First() != Thread.CurrentThread.ManagedThreadId, "Native single owner");
                queue.Say("closed",false); queue.Stop(); queue.Shutdown();
                Require(!calls.Contains("closed"), "Closed queue");
            }
            using (var ready = new ManualResetEventSlim(false))
            {
                var output = new ConcurrentQueue<string>();
                int rejectedBefore = DebugLogger.Warnings.Count;
                var queue = new SpeechQueue(() => { if(!ready.Wait(5000)) throw new Exception("timeout"); },
                    (text,interrupt) => output.Enqueue(text), () => { }, () => { });
                try
                {
                    for(int i=0;i<130;i++) queue.Say("item "+i,false);
                    Require(DebugLogger.Warnings.Count == rejectedBefore+2, "Bounded queue rejects overflow");
                    ready.Set();
                    Require(SpinWait.SpinUntil(() => output.Count == 128,2000), "Bounded FIFO output");
                }
                finally { ready.Set(); queue.Shutdown(); }
                Require(output.SequenceEqual(Enumerable.Range(0,128).Select(i=>"item "+i)), "FIFO dispatch");
            }
        }
    }
}
