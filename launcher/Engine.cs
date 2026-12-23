using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.Win32;

namespace StoneshardCoop
{
    public class Engine
    {
        public const string LauncherVersion = "1.0";
        public const string AppId = "625960";
        public const string Repo = "https://github.com/Vangola2/stoneshard-coop";
        public const string ModFile = "stoneshard_coop.win";

        public string Home;
        public KeyFile Set;
        public string BaseUrl = Repo + "/releases/";
        public Action<string, int> Report = delegate { };

        string SetPath { get { return Path.Combine(Home, "settings.ini"); } }
        string Cache { get { return Path.Combine(Home, "cache"); } }
        public string Game { get { return Set["game"]; } }
        public string ModPath { get { return Path.Combine(Game, ModFile); } }
        public string Installed { get { return Game != "" && File.Exists(ModPath) ? Set["installed"] : ""; } }
        public string Pinned { get { return Set["pinned"]; } }
        public bool TestChannel { get { return Set["channel"] == "test"; } }

        public Engine(string home)
        {
            Home = home;
            Set = KeyFile.Load(SetPath);
            if (!IsGame(Game)) Set["game"] = FindGame();
        }
        public void Save() { Set.Save(SetPath); }

        public static bool IsGame(string dir)
        {
            try { return !string.IsNullOrEmpty(dir) && File.Exists(Path.Combine(dir, "StoneShard.exe")); }
            catch { return false; }
        }

        static string Unescape(string s) { return s.Replace("\\\\", "\\"); }

        static List<string> Libraries()
        {
            List<string> roots = new List<string>();
            string[,] keys = {
                { @"HKEY_CURRENT_USER\Software\Valve\Steam", "SteamPath" },
                { @"HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam", "InstallPath" },
                { @"HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam", "InstallPath" } };
            for (int i = 0; i < 3; i++)
            {
                try
                {
                    string p = Registry.GetValue(keys[i, 0], keys[i, 1], null) as string;
                    if (!string.IsNullOrEmpty(p)) roots.Add(p.Replace('/', '\\'));
                }
                catch { }
            }
            List<string> all = new List<string>(roots);
            foreach (string r in roots)
            {
                try
                {
                    string vdf = Path.Combine(Path.Combine(r, "steamapps"), "libraryfolders.vdf");
                    if (!File.Exists(vdf)) continue;
                    foreach (Match m in Regex.Matches(File.ReadAllText(vdf), "\"path\"\\s+\"([^\"]+)\"")) all.Add(Unescape(m.Groups[1].Value));
                }
                catch { }
            }
            return all;
        }

        static string FindGame()
        {
            foreach (string lib in Libraries())
            {
                try
                {
                    string apps = Path.Combine(lib, "steamapps"), dir = "Stoneshard";
                    string acf = Path.Combine(apps, "appmanifest_" + AppId + ".acf");
                    if (File.Exists(acf))
                    {
                        Match m = Regex.Match(File.ReadAllText(acf), "\"installdir\"\\s+\"([^\"]+)\"");
                        if (m.Success) dir = Unescape(m.Groups[1].Value);
                    }
                    string p = Path.Combine(Path.Combine(apps, "common"), dir);
                    if (IsGame(p)) return p;
                }
                catch { }
            }
            return "";
        }

        // The name of the Steam branch, "" for the normal one, null when it cannot be read.
        string Branch()
        {
            try
            {
                string acf = Path.Combine(Path.GetDirectoryName(Path.GetDirectoryName(Game.TrimEnd('\\', '/'))), "appmanifest_" + AppId + ".acf");
                if (!File.Exists(acf)) return null;
                Match m = Regex.Match(File.ReadAllText(acf), "\"BetaKey\"\\s+\"([^\"]*)\"", RegexOptions.IgnoreCase);
                return m.Success ? m.Groups[1].Value : "";
            }
            catch { return null; }
        }

        string ChannelUrl { get { return BaseUrl + (TestChannel ? "download/test/" : "latest/download/"); } }

        string FindBase(string sha)
        {
            bool any = false;
            foreach (string n in new string[] { "data.win", "vanilla.win" })
            {
                string p = Path.Combine(Game, n);
                if (!File.Exists(p)) continue;
                any = true;
                FileInfo fi = new FileInfo(p);
                string mark = fi.Length + "/" + fi.LastWriteTimeUtc.Ticks, key = "sha_" + n;
                string[] old = Set[key].Split('|');
                string got;
                if (old.Length == 2 && old[0] == mark) got = old[1];
                else
                {
                    Report(T.S("Проверяю версию игры...", "Checking the game version..."), -1);
                    got = Hash.FileSha(p);
                    Set[key] = mark + "|" + got;
                    Save();
                }
                if (got == sha) return p;
            }
            if (!any) throw new UserError(T.S("В папке игры нет файла data.win. В Steam: Stoneshard → Свойства → Установленные файлы → Проверить целостность.",
                "data.win is missing from the game folder. In Steam: Stoneshard → Properties → Installed Files → Verify integrity."));
            string b = Branch();
            if (b != null && b != "modbranch")
                throw new UserError(T.S("Игру надо один раз переключить на ветку для модов:\r\n\r\n1. Steam → Stoneshard → правая кнопка → Свойства\r\n2. «Бета-версии» → выбери modbranch\r\n3. Дождись загрузки и нажми «Проверить снова»",
                    "Switch the game to the modding branch once:\r\n\r\n1. Steam → Stoneshard → right click → Properties\r\n2. \"Betas\" → choose modbranch\r\n3. Wait for the download and press \"Check again\""));
            throw new UserError(T.S("Эта версия игры моду незнакома. Скорее всего, Stoneshard обновилась, а мод под неё ещё не вышел. Обычная игра работает как всегда.\r\n\r\nЕсли ты менял data.win другими модами, верни оригинал: Steam → Свойства → Установленные файлы → Проверить целостность.",
                "The mod does not know this game version. Most likely Stoneshard was updated and the mod is not ready for it yet. The normal game still works.\r\n\r\nIf other mods changed data.win, restore it: Steam → Properties → Installed Files → Verify integrity."));
        }

        bool Ready(Manifest m)
        {
            if (Installed != m.Version || Set["result"] != m.ResultSha) return false;
            FileInfo fi = new FileInfo(ModPath);
            return Set["mark"] == fi.Length + "/" + fi.LastWriteTimeUtc.Ticks;
        }

        string CachedPatch(string v) { return Path.Combine(Cache, v + ".patch"); }
        string CachedText(string v) { return Path.Combine(Cache, v + ".txt"); }

        void Install(Manifest m, byte[] patch)
        {
            string src = FindBase(m.BaseSha);
            Report(T.S("Ставлю мод ", "Installing the mod ") + m.Version + "...", -1);
            byte[] result;
            try { result = Delta.Apply(File.ReadAllBytes(src), patch); }
            catch (InvalidDataException) { throw new UserError(T.S("Патч повреждён, мод не изменён.", "The patch is damaged, the mod was not changed.")); }
            if (Hash.Bytes(result) != m.ResultSha) throw new UserError(T.S("Патч лёг неправильно, мод не изменён.", "The patched file is wrong, the mod was not changed."));
            string tmp = ModPath + ".tmp";
            try
            {
                File.WriteAllBytes(tmp, result);
                if (File.Exists(ModPath)) File.Delete(ModPath);
                File.Move(tmp, ModPath);
            }
            catch (UnauthorizedAccessException) { throw new UserError(T.S("Нет доступа к папке игры, или игра сейчас открыта. Закрой игру и нажми «Проверить снова».", "The game folder is not writable, or the game is open. Close the game and press \"Check again\".")); }
            catch (IOException e) { throw new UserError(T.S("Не получилось записать мод. Закрой игру и проверь, что на диске есть 200 МБ.\r\n\r\n", "Could not write the mod. Close the game and check that the disk has 200 MB free.\r\n\r\n") + e.Message); }
            FileInfo fi = new FileInfo(ModPath);
            if (Set["installed"] != m.Version && Set["installed"] != "") Set["previous"] = Set["installed"];
            Set["installed"] = m.Version;
            Set["result"] = m.ResultSha;
            Set["mark"] = fi.Length + "/" + fi.LastWriteTimeUtc.Ticks;
            Save();
        }

        public string Notes()
        {
            try { return Manifest.Parse(File.ReadAllText(CachedText(Installed), Encoding.UTF8)).Notes; }
            catch { return ""; }
        }

        // Brings the mod up to date. Returns the text for the status line.
        public string Update()
        {
            if (!IsGame(Game)) throw new UserError(T.S("Не нашёл Stoneshard. Нажми «Папка игры» и укажи, где лежит StoneShard.exe.", "Stoneshard was not found. Press \"Game folder\" and choose where StoneShard.exe is."));
            if (Pinned != "")
            {
                if (Installed != Pinned) UsePrevious(Pinned);
                return T.S("Версия ", "Version ") + Pinned + T.S(" закреплена, обновления выключены", " is pinned, updates are off");
            }
            Manifest m;
            try
            {
                Report(T.S("Ищу обновления...", "Looking for updates..."), -1);
                m = Manifest.Parse(Encoding.UTF8.GetString(Net.Get(ChannelUrl + "manifest.txt", 1 << 20, null)));
            }
            catch (WebException e)
            {
                HttpWebResponse r = e.Response as HttpWebResponse;
                bool none = r != null && r.StatusCode == HttpStatusCode.NotFound;
                if (Installed != "")
                {
                    FindBase(Manifest.Parse(File.ReadAllText(CachedText(Installed), Encoding.UTF8)).BaseSha);
                    return none ? T.S("В этом канале пока нет версий, стоит ", "This channel has no versions yet, installed: ") + Installed
                                : T.S("Нет связи с GitHub, запускаю версию ", "GitHub cannot be reached, using version ") + Installed;
                }
                if (none) throw new UserError(T.S("В этом канале ещё нет ни одной версии мода.", "This channel has no version of the mod yet."));
                throw new UserError(T.S("Нет связи с GitHub. Проверь интернет и нажми «Проверить снова».", "GitHub cannot be reached. Check the internet and press \"Check again\"."));
            }
            if (Ready(m))
            {
                FindBase(m.BaseSha);
                return T.S("Стоит последняя версия: ", "Up to date: ") + m.Version;
            }
            FindBase(m.BaseSha);
            byte[] patch = null;
            if (File.Exists(CachedPatch(m.Version)))
            {
                patch = File.ReadAllBytes(CachedPatch(m.Version));
                if (Hash.Bytes(patch) != m.PatchSha) patch = null;
            }
            if (patch == null)
            {
                string line = T.S("Скачиваю версию ", "Downloading version ") + m.Version + "...";
                Report(line, 0);
                try { patch = Net.Get(ChannelUrl + m.Patch, m.PatchSize + 1, delegate (int p) { Report(line, p); }); }
                catch (WebException) { throw new UserError(T.S("Обновление не скачалось. Нажми «Проверить снова».", "The update did not download. Press \"Check again\".")); }
                catch (IOException) { throw new UserError(T.S("Обновление не скачалось. Нажми «Проверить снова».", "The update did not download. Press \"Check again\".")); }
                if (Hash.Bytes(patch) != m.PatchSha) throw new UserError(T.S("Обновление скачалось с ошибкой. Нажми «Проверить снова».", "The update arrived damaged. Press \"Check again\"."));
            }
            Install(m, patch);
            Directory.CreateDirectory(Cache);
            File.WriteAllBytes(CachedPatch(m.Version), patch);
            File.WriteAllText(CachedText(m.Version), m.Text, new UTF8Encoding(false));
            foreach (string f in Directory.GetFiles(Cache))
            {
                string v = Path.GetFileNameWithoutExtension(f);
                if (v != Installed && v != Set["previous"]) File.Delete(f);
            }
            return T.S("Мод обновлён до версии ", "The mod was updated to version ") + m.Version;
        }

        public bool HasPrevious { get { string p = Set["previous"]; return p != "" && p != Installed && File.Exists(CachedPatch(p)) && File.Exists(CachedText(p)); } }

        public void UsePrevious(string v)
        {
            Manifest m = Manifest.Parse(File.ReadAllText(CachedText(v), Encoding.UTF8));
            byte[] patch = File.ReadAllBytes(CachedPatch(v));
            if (Hash.Bytes(patch) != m.PatchSha) throw new UserError(T.S("Сохранённая версия повреждена.", "The saved version is damaged."));
            Install(m, patch);
        }

        public ProcessStartInfo LaunchInfo()
        {
            string id = Path.Combine(Game, "steam_appid.txt");
            if (!File.Exists(id))
            {
                File.WriteAllText(id, AppId);
                Set["made_appid"] = "1";
                Save();
            }
            ProcessStartInfo p = new ProcessStartInfo(Path.Combine(Game, "StoneShard.exe"), "-game \"" + ModPath + "\"");
            p.WorkingDirectory = Game;
            p.UseShellExecute = false;
            return p;
        }

        public void Remove()
        {
            if (Game != "")
            {
                if (File.Exists(ModPath)) File.Delete(ModPath);
                if (File.Exists(ModPath + ".tmp")) File.Delete(ModPath + ".tmp");
                string id = Path.Combine(Game, "steam_appid.txt");
                if (Set["made_appid"] == "1" && File.Exists(id)) File.Delete(id);
            }
            if (Directory.Exists(Cache)) foreach (string f in Directory.GetFiles(Cache)) File.Delete(f);
            foreach (string k in new string[] { "installed", "previous", "pinned", "result", "mark", "made_appid" }) Set[k] = "";
            Save();
        }
    }
}
