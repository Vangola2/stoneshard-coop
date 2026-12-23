using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace StoneshardCoop
{
    public class UserError : Exception
    {
        public UserError(string text) : base(text) { }
    }

    public static class T
    {
        public static bool Ru = IsRu();
        static bool IsRu()
        {
            string l = System.Globalization.CultureInfo.CurrentUICulture.TwoLetterISOLanguageName;
            return l == "ru" || l == "uk" || l == "be";
        }
        public static string S(string ru, string en) { return Ru ? ru : en; }
    }

    // key=value text files: the settings and the release manifest
    public class KeyFile
    {
        public Dictionary<string, string> Map = new Dictionary<string, string>();
        public string this[string key]
        {
            get { string v; return Map.TryGetValue(key, out v) ? v : ""; }
            set { Map[key] = value ?? ""; }
        }
        public static KeyFile Parse(string text)
        {
            KeyFile f = new KeyFile();
            foreach (string raw in text.Replace("\r", "").Split('\n'))
            {
                string line = raw.Trim('\uFEFF', ' ');
                int eq = line.IndexOf('=');
                if (eq > 0 && line[0] != '#') f.Map[line.Substring(0, eq).Trim()] = line.Substring(eq + 1).Trim();
            }
            return f;
        }
        public static KeyFile Load(string path)
        {
            return File.Exists(path) ? Parse(File.ReadAllText(path, Encoding.UTF8)) : new KeyFile();
        }
        public string Text()
        {
            StringBuilder b = new StringBuilder();
            foreach (KeyValuePair<string, string> p in Map) b.Append(p.Key).Append('=').Append(p.Value.Replace("\r", "").Replace("\n", "\\n")).Append("\r\n");
            return b.ToString();
        }
        public void Save(string path)
        {
            Directory.CreateDirectory(Path.GetDirectoryName(path));
            File.WriteAllText(path, Text(), new UTF8Encoding(false));
        }
    }

    public class Manifest
    {
        public string Version, Patch, PatchSha, BaseSha, ResultSha, Notes, Text;
        public long PatchSize;
        static bool Name(string s) { return Regex.IsMatch(s, @"^[0-9A-Za-z][0-9A-Za-z._-]{0,63}$") && !s.Contains(".."); }
        static bool Sha(string s) { return Regex.IsMatch(s, "^[0-9a-f]{64}$"); }
        public static Manifest Parse(string text)
        {
            KeyFile f = KeyFile.Parse(text);
            Manifest m = new Manifest();
            m.Text = text;
            m.Version = f["version"]; m.Patch = f["patch"]; m.PatchSha = f["patch_sha256"].ToLowerInvariant();
            m.BaseSha = f["base_sha256"].ToLowerInvariant(); m.ResultSha = f["result_sha256"].ToLowerInvariant();
            m.Notes = f["notes"].Replace("\\n", "\r\n");
            long.TryParse(f["patch_size"], out m.PatchSize);
            if (!Name(m.Version) || !Name(m.Patch) || !Sha(m.PatchSha) || !Sha(m.BaseSha) || !Sha(m.ResultSha) || m.PatchSize <= 0 || m.PatchSize > 200L << 20)
                throw new UserError(T.S("Файл обновления повреждён или неполный.", "The update description is damaged or incomplete."));
            return m;
        }
    }

    public static class Hash
    {
        public static string Bytes(byte[] data)
        {
            using (SHA256 h = SHA256.Create()) return Hex(h.ComputeHash(data));
        }
        public static string FileSha(string path)
        {
            using (SHA256 h = SHA256.Create())
            using (FileStream s = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite, 1 << 20)) return Hex(h.ComputeHash(s));
        }
        static string Hex(byte[] b)
        {
            StringBuilder t = new StringBuilder();
            foreach (byte x in b) t.Append(x.ToString("x2"));
            return t.ToString();
        }
    }

    // Binary patch: it holds only the differences between two files.
    // "SCPATCH1", base length, target length, then deflate of: ops, differences, new bytes.
    public static class Delta
    {
        const string Magic = "SCPATCH1";
        const int W = 16;
        const uint Mul = 16777619;

        static bool Same(byte[] a, int i, byte[] b, int j)
        {
            if (i < 0 || j < 0 || i + W > a.Length || j + W > b.Length) return false;
            for (int k = 0; k < W; k++) if (a[i + k] != b[j + k]) return false;
            return true;
        }
        static uint Roll(byte[] d, int p)
        {
            uint h = 0;
            for (int k = 0; k < W; k++) h = h * Mul + d[p + k] + 1;
            return h;
        }
        static int Slot(uint h) { return (int)((h * 2654435761u) >> 8); }

        public static byte[] Make(byte[] src, byte[] dst)
        {
            int[] table = new int[1 << 24];
            for (int p = 0; p + W <= src.Length; p += W) table[Slot(Roll(src, p))] = p + 1;
            uint top = 1;
            for (int k = 0; k < W - 1; k++) top *= Mul;

            MemoryStream ops = new MemoryStream(), diff = new MemoryStream(), lit = new MemoryStream();
            BinaryWriter ow = new BinaryWriter(ops);
            int litStart = 0, i = 0, lastEnd = 0, delta = 0;
            uint h = 0; bool have = false;
            while (i + W <= dst.Length)
            {
                int m = -1;
                if (Same(src, i + delta, dst, i)) m = i + delta;
                else
                {
                    if (!have) { h = Roll(dst, i); have = true; }
                    int c = table[Slot(h)] - 1;
                    if (c >= 0 && Same(src, c, dst, i)) m = c;
                }
                if (m < 0)
                {
                    if (have && i + W < dst.Length) h = (h - (dst[i] + 1u) * top) * Mul + dst[i + W] + 1;
                    i++;
                    continue;
                }
                int back = 0, score = 0, best = 0;
                for (int k = 1; i - k >= lastEnd && m - k >= 0; k++)
                {
                    score += src[m - k] == dst[i - k] ? 1 : -1;
                    if (score > best) { best = score; back = k; }
                    if (score < best - 24) break;
                }
                int len = W; score = W; best = W;
                for (int k = W; i + k < dst.Length && m + k < src.Length; k++)
                {
                    score += src[m + k] == dst[i + k] ? 1 : -1;
                    if (score > best) { best = score; len = k + 1; }
                    if (score < best - 24) break;
                }
                int a = i - back, s = m - back, n = len + back;
                ow.Write(a - litStart); ow.Write(s); ow.Write(n);
                lit.Write(dst, litStart, a - litStart);
                for (int k = 0; k < n; k++) diff.WriteByte((byte)(dst[a + k] - src[s + k]));
                delta = s - a;
                i = a + n; litStart = i; lastEnd = i; have = false;
            }
            ow.Write(dst.Length - litStart); ow.Write(0); ow.Write(0);
            lit.Write(dst, litStart, dst.Length - litStart);

            MemoryStream o = new MemoryStream();
            BinaryWriter w = new BinaryWriter(o);
            w.Write(Encoding.ASCII.GetBytes(Magic)); w.Write(src.Length); w.Write(dst.Length);
            w.Write((int)ops.Length); w.Write((int)diff.Length); w.Write((int)lit.Length);
            w.Flush();
            using (DeflateStream z = new DeflateStream(o, CompressionLevel.Optimal, true))
            {
                ops.WriteTo(z); diff.WriteTo(z); lit.WriteTo(z);
            }
            return o.ToArray();
        }

        static byte[] Read(Stream s, int n)
        {
            byte[] b = new byte[n];
            int at = 0;
            while (at < n)
            {
                int r = s.Read(b, at, n - at);
                if (r <= 0) throw new InvalidDataException("patch is cut off");
                at += r;
            }
            return b;
        }

        public static byte[] Apply(byte[] src, byte[] patch)
        {
            BinaryReader r = new BinaryReader(new MemoryStream(patch));
            if (Encoding.ASCII.GetString(r.ReadBytes(8)) != Magic) throw new InvalidDataException("not a patch");
            int sl = r.ReadInt32(), dl = r.ReadInt32(), ol = r.ReadInt32(), fl = r.ReadInt32(), ll = r.ReadInt32();
            if (sl != src.Length || dl < 0 || dl > 1 << 30 || ol < 0 || ol % 12 != 0 || fl < 0 || fl > dl || ll < 0 || ll > dl || ol > 200 << 20) throw new InvalidDataException("bad patch header");
            byte[] ops, diff, lit;
            using (DeflateStream z = new DeflateStream(r.BaseStream, CompressionMode.Decompress))
            {
                ops = Read(z, ol); diff = Read(z, fl); lit = Read(z, ll);
            }
            byte[] dst = new byte[dl];
            int at = 0, fp = 0, lp = 0;
            for (int k = 0; k < ol; k += 12)
            {
                int l = BitConverter.ToInt32(ops, k), s = BitConverter.ToInt32(ops, k + 4), n = BitConverter.ToInt32(ops, k + 8);
                if (l < 0 || n < 0 || s < 0 || l > ll - lp || n > fl - fp || l > dl - at || n > dl - at - l || s > sl - n) throw new InvalidDataException("bad patch data");
                Buffer.BlockCopy(lit, lp, dst, at, l);
                lp += l; at += l;
                for (int j = 0; j < n; j++) dst[at + j] = (byte)(diff[fp + j] + src[s + j]);
                fp += n; at += n;
            }
            if (at != dl) throw new InvalidDataException("patch does not fill the file");
            return dst;
        }
    }

    public static class Net
    {
        class Client : WebClient
        {
            protected override WebRequest GetWebRequest(Uri u)
            {
                WebRequest q = base.GetWebRequest(u);
                q.Timeout = 20000;
                HttpWebRequest hq = q as HttpWebRequest;
                if (hq != null)
                {
                    hq.UserAgent = "StoneshardCoopLauncher";
                    hq.ReadWriteTimeout = 30000;
                    hq.CachePolicy = new System.Net.Cache.RequestCachePolicy(System.Net.Cache.RequestCacheLevel.NoCacheNoStore);
                }
                return q;
            }
        }
        public static byte[] Get(string url, long max, Action<int> progress)
        {
            ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072;
            using (Client c = new Client())
            using (Stream s = c.OpenRead(url))
            {
                long total = 0;
                long.TryParse(c.ResponseHeaders["Content-Length"], out total);
                MemoryStream o = new MemoryStream();
                byte[] b = new byte[65536];
                int n;
                while ((n = s.Read(b, 0, b.Length)) > 0)
                {
                    o.Write(b, 0, n);
                    if (o.Length > max) throw new InvalidDataException("too large");
                    if (progress != null && total > 0) progress((int)(o.Length * 100 / total));
                }
                return o.ToArray();
            }
        }
    }
}
