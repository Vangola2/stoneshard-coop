using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Windows.Forms;

namespace StoneshardCoop
{
    // The author's tool: original data.win + the build from ModShardLauncher -> files for a GitHub release.
    public static class Release
    {
        public static string FindVersion(byte[] data)
        {
            byte[] key = Encoding.ASCII.GetBytes("CO-OP ");
            for (int i = 0; i + 24 < data.Length; i++)
            {
                if (data[i] != key[0] || data[i + 1] != key[1] || data[i + 2] != key[2] || data[i + 3] != key[3] || data[i + 4] != key[4] || data[i + 5] != key[5]) continue;
                Match m = Regex.Match(Encoding.ASCII.GetString(data, i + 6, 16), @"^(\d+(\.\d+)+):");
                if (m.Success) return m.Groups[1].Value;
            }
            return "";
        }
        public static string Make(string orig, string mod, string outDir, string notes)
        {
            byte[] a = File.ReadAllBytes(orig), b = File.ReadAllBytes(mod);
            if (FindVersion(a) != "") throw new UserError("Первый файл уже с модом. Нужен чистый data.win / vanilla.win.");
            string v = FindVersion(b);
            if (v == "") throw new UserError("Во втором файле нет мода: не нашёл в нём надпись CO-OP с версией.");
            byte[] p = Delta.Make(a, b);
            if (Hash.Bytes(Delta.Apply(a, p)) != Hash.Bytes(b)) throw new UserError("Патч не прошёл проверку, релиз не создан.");
            string dir = Path.Combine(outDir, v);
            Directory.CreateDirectory(dir);
            KeyFile f = new KeyFile();
            f["version"] = v; f["patch"] = "coop-" + v + ".patch"; f["patch_size"] = p.Length.ToString();
            f["patch_sha256"] = Hash.Bytes(p); f["base_sha256"] = Hash.Bytes(a); f["result_sha256"] = Hash.Bytes(b); f["notes"] = notes;
            File.WriteAllBytes(Path.Combine(dir, f["patch"]), p);
            File.WriteAllText(Path.Combine(dir, "manifest.txt"), f.Text(), new UTF8Encoding(false));
            return dir;
        }
    }

    public class ReleaseWindow : Form
    {
        TextBox orig = new TextBox(), mod = new TextBox(), notes = new TextBox();
        Label status = new Label();
        Button go = new Button();

        void Row(string text, TextBox box, int y)
        {
            Label l = new Label(); l.Text = text; l.SetBounds(12, y, 500, 20); Controls.Add(l);
            box.SetBounds(12, y + 22, 470, 24); Controls.Add(box);
            Button b = new Button(); b.Text = "..."; b.SetBounds(488, y + 21, 40, 26); Controls.Add(b);
            b.Click += delegate { using (OpenFileDialog d = new OpenFileDialog()) { d.Filter = "*.win|*.win"; if (d.ShowDialog(this) == DialogResult.OK) box.Text = d.FileName; } };
        }

        public ReleaseWindow(string game)
        {
            Text = "Stoneshard Co-op: сделать релиз";
            AutoScaleDimensions = new SizeF(96, 96); AutoScaleMode = AutoScaleMode.Dpi;
            Font = new Font("Segoe UI", 9.75f);
            FormBorderStyle = FormBorderStyle.FixedSingle; MaximizeBox = false; StartPosition = FormStartPosition.CenterScreen;
            Row("Чистая игра (data.win или vanilla.win):", orig, 10);
            Row("Сборка с модом из MSL (coop.win):", mod, 62);
            Label l = new Label(); l.Text = "Что нового (игроки увидят это в лаунчере):"; l.SetBounds(12, 116, 500, 20); Controls.Add(l);
            notes.Multiline = true; notes.AcceptsReturn = true; notes.ScrollBars = ScrollBars.Vertical; notes.SetBounds(12, 138, 516, 130); Controls.Add(notes);
            go.Text = "Сделать релиз"; go.SetBounds(12, 278, 516, 40); Controls.Add(go);
            status.SetBounds(12, 326, 516, 44); Controls.Add(status);
            ClientSize = new Size(540, 376);
            if (game != "")
            {
                string v = Path.Combine(game, "vanilla.win");
                orig.Text = File.Exists(v) ? v : Path.Combine(game, "data.win");
                mod.Text = Path.Combine(game, "coop.win");
            }
            go.Click += delegate
            {
                string a = orig.Text, b = mod.Text, n = notes.Text;
                go.Enabled = false; status.Text = "Считаю разницу и проверяю, это до минуты...";
                Thread t = new Thread(delegate ()
                {
                    string dir = null, err = null;
                    try { dir = Release.Make(a, b, Path.Combine(Path.GetDirectoryName(Application.ExecutablePath), "releases"), n); }
                    catch (Exception e) { err = e is UserError ? e.Message : e.ToString(); }
                    BeginInvoke((MethodInvoker)delegate
                    {
                        go.Enabled = true;
                        status.Text = err == null ? "Готово. Перетащи оба файла из папки в релиз на GitHub." : "Не вышло.";
                        if (err != null) MessageBox.Show(this, err); else Process.Start("explorer.exe", "\"" + dir + "\"");
                    });
                });
                t.IsBackground = true; t.Start();
            };
        }

        [STAThread]
        static int Main(string[] args)
        {
            if (args.Length >= 3)
            {
                Console.WriteLine(Release.Make(args[0], args[1], args[2], args.Length > 3 ? args[3] : ""));
                return 0;
            }
            Application.EnableVisualStyles();
            Engine e = new Engine(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "StoneshardCoopLauncher"));
            Application.Run(new ReleaseWindow(e.Game));
            return 0;
        }
    }
}
