using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Threading;
using System.Windows.Forms;

[assembly: AssemblyTitle("Stoneshard Co-op Launcher")]
[assembly: AssemblyProduct("Stoneshard Co-op Launcher (unofficial fan mod)")]
[assembly: AssemblyVersion("1.0.2.0")]
[assembly: AssemblyFileVersion("1.0.2.0")]

namespace StoneshardCoop
{
    public class Window : Form
    {
        readonly Engine E;
        Label status = new Label();
        TextBox notes = new TextBox();
        ProgressBar bar = new ProgressBar();
        Button play, folder, link, back, remove, props;
        CheckBox test = new CheckBox();
        bool ok, busy;

        static readonly Color Bg = Color.FromArgb(24, 21, 27), Panel = Color.FromArgb(38, 33, 42), Fg = Color.FromArgb(222, 214, 200), Gold = Color.FromArgb(214, 178, 104), Dim = Color.FromArgb(150, 142, 134);

        Button Make(string text, int x, int y, int w, int h, EventHandler click)
        {
            Button b = new Button();
            b.Text = text; b.SetBounds(x, y, w, h);
            b.FlatStyle = FlatStyle.Flat; b.BackColor = Panel; b.ForeColor = Fg;
            b.FlatAppearance.BorderColor = Color.FromArgb(86, 74, 60);
            b.Click += click;
            Controls.Add(b);
            return b;
        }

        public Window(Engine engine)
        {
            E = engine;
            Text = "Stoneshard Co-op";
            AutoScaleDimensions = new SizeF(96, 96);
            AutoScaleMode = AutoScaleMode.Dpi;
            Font = new Font("Segoe UI", 9.75f);
            BackColor = Bg; ForeColor = Fg;
            FormBorderStyle = FormBorderStyle.FixedSingle; MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;

            Label title = new Label();
            title.Text = "Stoneshard Co-op"; title.Font = new Font("Segoe UI", 19f, FontStyle.Bold); title.ForeColor = Gold;
            title.SetBounds(18, 12, 400, 40);
            Controls.Add(title);
            Label sub = new Label();
            sub.Text = T.S("Неофициальный фанатский мод, лаунчер ", "Unofficial fan mod, launcher ") + Engine.LauncherVersion; sub.ForeColor = Dim;
            sub.SetBounds(21, 52, 400, 22);
            Controls.Add(sub);

            notes.SetBounds(20, 84, 520, 176);
            notes.Multiline = true; notes.ReadOnly = true; notes.ScrollBars = ScrollBars.Vertical;
            notes.BackColor = Panel; notes.ForeColor = Fg; notes.BorderStyle = BorderStyle.FixedSingle; notes.TabStop = false;
            Controls.Add(notes);

            status.SetBounds(20, 268, 520, 24);
            Controls.Add(status);
            bar.SetBounds(20, 294, 520, 8);
            Controls.Add(bar);

            play = Make(T.S("ИГРАТЬ", "PLAY"), 20, 314, 330, 50, delegate { if (ok) Play(); else Check(); });
            play.Font = new Font("Segoe UI", 14f, FontStyle.Bold); play.ForeColor = Gold;
            props = Make(T.S("Свойства в Steam", "Steam properties"), 360, 314, 180, 50, delegate { Open("steam://gameproperties/" + Engine.AppId); });

            folder = Make(T.S("Папка игры", "Game folder"), 20, 376, 124, 30, delegate { ChooseFolder(); });
            link = Make(T.S("Ярлык", "Shortcut"), 152, 376, 124, 30, delegate { Shortcut(true); });
            back = Make("", 284, 376, 256, 30, delegate { Back(); });
            remove = Make(T.S("Удалить мод", "Remove the mod"), 20, 412, 256, 30, delegate { RemoveMod(); });
            test.Text = T.S("Тестовые версии", "Test versions"); test.SetBounds(290, 415, 250, 26);
            test.Checked = E.TestChannel;
            test.CheckedChanged += delegate { E.Set["channel"] = test.Checked ? "test" : ""; E.Set["pinned"] = ""; E.Save(); Check(); };
            Controls.Add(test);
            ClientSize = new Size(560, 456);

            Shown += delegate { Check(); };
            FormClosing += delegate (object s, FormClosingEventArgs a) { if (busy) a.Cancel = true; };
        }

        static void Open(string url)
        {
            try { ProcessStartInfo p = new ProcessStartInfo(url); p.UseShellExecute = true; Process.Start(p); }
            catch (Exception e) { MessageBox.Show(e.Message, "Stoneshard Co-op"); }
        }

        void Fresh(string line)
        {
            status.Text = line;
            play.Text = ok ? T.S("ИГРАТЬ", "PLAY") : T.S("Проверить снова", "Check again");
            foreach (Control c in new Control[] { play, folder, link, back, remove, test, props }) c.Enabled = !busy;
            remove.Enabled = !busy && E.Installed != "";
            back.Text = E.Pinned != "" ? T.S("Снова включить обновления", "Turn updates on again") : T.S("Вернуть прошлую версию", "Go back one version");
            back.Enabled = !busy && (E.Pinned != "" || E.HasPrevious);
            bar.Visible = busy;
        }

        void Run(Func<string> work)
        {
            if (busy) return;
            busy = true; ok = false;
            bar.Style = ProgressBarStyle.Marquee;
            Fresh("...");
            E.Report = delegate (string line, int part)
            {
                BeginInvoke((MethodInvoker)delegate
                {
                    status.Text = line;
                    bar.Style = part < 0 ? ProgressBarStyle.Marquee : ProgressBarStyle.Continuous;
                    if (part >= 0) bar.Value = Math.Min(100, part);
                });
            };
            Thread t = new Thread(delegate ()
            {
                string line = "", error = null;
                try { line = work(); }
                catch (UserError e) { error = e.Message; }
                catch (Exception e) { error = T.S("Неожиданная ошибка:", "Unexpected error:") + "\r\n" + e; }
                BeginInvoke((MethodInvoker)delegate
                {
                    busy = false;
                    ok = error == null && E.Installed != "";
                    notes.Text = error ?? E.Notes();
                    notes.ForeColor = error == null ? Fg : Color.FromArgb(240, 150, 110);
                    Fresh(error == null ? line : T.S("Играть пока нельзя", "Not ready to play"));
                    if (ok && E.Set["asked_link"] == "") { E.Set["asked_link"] = "1"; E.Save(); if (Ask(T.S("Создать ярлык Stoneshard Co-op на рабочем столе?", "Create a Stoneshard Co-op shortcut on the desktop?"))) Shortcut(false); }
                });
            });
            t.IsBackground = true;
            t.Start();
        }

        bool Ask(string text) { return MessageBox.Show(this, text, "Stoneshard Co-op", MessageBoxButtons.YesNo) == DialogResult.Yes; }

        void Check() { Run(delegate { return E.Update(); }); }

        void Back()
        {
            if (E.Pinned != "") { E.Set["pinned"] = ""; E.Save(); Check(); return; }
            string v = E.Set["previous"];
            Run(delegate { E.UsePrevious(v); E.Set["pinned"] = v; E.Save(); return T.S("Вернул версию ", "Went back to version ") + v; });
        }

        void Play()
        {
            if (Process.GetProcessesByName("steam").Length == 0)
            {
                Open("steam://open/main");
                MessageBox.Show(this, T.S("Steam не запущен. Дождись, пока он откроется, и нажми «Играть» ещё раз.", "Steam is not running. Wait until it opens and press Play again."), "Stoneshard Co-op");
                return;
            }
            try { Process.Start(E.LaunchInfo()); Close(); }
            catch (Exception e) { MessageBox.Show(this, e.Message, "Stoneshard Co-op"); }
        }

        void ChooseFolder()
        {
            using (OpenFileDialog d = new OpenFileDialog())
            {
                d.Filter = "StoneShard.exe|StoneShard.exe";
                if (E.Game != "") d.InitialDirectory = E.Game;
                if (d.ShowDialog(this) != DialogResult.OK) return;
                E.Set["game"] = Path.GetDirectoryName(d.FileName);
                E.Save();
                Check();
            }
        }

        static string LinkPath { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "Stoneshard Co-op.lnk"); } }

        void Shortcut(bool tell)
        {
            try
            {
                Type t = Type.GetTypeFromProgID("WScript.Shell");
                object shell = Activator.CreateInstance(t);
                object s = t.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { LinkPath });
                Type k = s.GetType();
                k.InvokeMember("TargetPath", BindingFlags.SetProperty, null, s, new object[] { Application.ExecutablePath });
                k.InvokeMember("WorkingDirectory", BindingFlags.SetProperty, null, s, new object[] { Path.GetDirectoryName(Application.ExecutablePath) });
                k.InvokeMember("IconLocation", BindingFlags.SetProperty, null, s, new object[] { Path.Combine(E.Game, "StoneShard.exe") + ",0" });
                k.InvokeMember("Save", BindingFlags.InvokeMethod, null, s, null);
                if (tell) MessageBox.Show(this, T.S("Ярлык на рабочем столе.", "The shortcut is on the desktop."), "Stoneshard Co-op");
            }
            catch (Exception e) { MessageBox.Show(this, T.S("Не вышло создать ярлык: ", "Could not create the shortcut: ") + e.Message, "Stoneshard Co-op"); }
        }

        void RemoveMod()
        {
            if (!Ask(T.S("Удалить мод? Обычная игра и сохранения останутся.", "Remove the mod? The normal game and the saves stay."))) return;
            try
            {
                E.Remove();
                if (File.Exists(LinkPath)) File.Delete(LinkPath);
                ok = false;
                notes.Text = T.S("Мод удалён. Сам лаунчер можно просто стереть.", "The mod is removed. The launcher itself can simply be deleted.");
                Fresh(T.S("Мод не установлен", "The mod is not installed"));
            }
            catch (Exception e) { MessageBox.Show(this, T.S("Закрой игру и попробуй ещё раз.\r\n", "Close the game and try again.\r\n") + e.Message, "Stoneshard Co-op"); }
        }

        // Asks a launcher that is already open to close, so that this one can start.
        static void CloseOthers()
        {
            int me = Process.GetCurrentProcess().Id;
            foreach (Process p in Process.GetProcesses())
            {
                try
                {
                    if (p.Id == me || !p.ProcessName.StartsWith("StoneshardCoopLauncher", StringComparison.OrdinalIgnoreCase)) continue;
                    p.CloseMainWindow();
                    if (!p.WaitForExit(3000)) { p.Kill(); p.WaitForExit(3000); }
                }
                catch { }
            }
        }

        static void Start(string[] args)
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.SetUnhandledExceptionMode(UnhandledExceptionMode.CatchException);
            Application.ThreadException += delegate (object o, ThreadExceptionEventArgs a) { Fail(a.Exception); };
            using (Mutex one = new Mutex(false, "StoneshardCoopLauncher"))
            {
                if (!Take(one, 0))
                {
                    DialogResult r = MessageBox.Show(T.S("Лаунчер уже открыт, возможно, это старая версия. Закрыть его и открыть этот?", "The launcher is already open, maybe an older version. Close it and open this one?"), "Stoneshard Co-op", MessageBoxButtons.YesNo);
                    if (r != DialogResult.Yes) return;
                    CloseOthers();
                    if (!Take(one, 5000)) throw new UserError(T.S("Не вышло закрыть старый лаунчер. Закрой его через диспетчер задач и попробуй снова.", "The old launcher did not close. End it in Task Manager and try again."));
                }
                string home = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "StoneshardCoopLauncher");
                Engine e = new Engine(home);
                if (args.Length == 2 && args[0] == "--url") e.BaseUrl = args[1];
                Application.Run(new Window(e));
                one.ReleaseMutex();
            }
        }

        static bool Take(Mutex m, int wait)
        {
            try { return m.WaitOne(wait); }
            catch (AbandonedMutexException) { return true; }
        }

        static void Fail(Exception e)
        {
            string text = e is UserError ? e.Message : e.ToString();
            try { File.WriteAllText(Path.Combine(Path.GetTempPath(), "StoneshardCoopLauncher_error.txt"), text); } catch { }
            MessageBox.Show(T.S("Лаунчер не смог запуститься:", "The launcher could not start:") + "\r\n\r\n" + text, "Stoneshard Co-op");
        }

        [STAThread]
        static void Main(string[] args)
        {
            try { Start(args); }
            catch (Exception e) { Fail(e); }
        }
    }
}
