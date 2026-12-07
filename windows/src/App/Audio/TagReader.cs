using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

namespace SoriAmp.Audio
{
    /// mp3가 아닌 파일의 태그. Mac판이 AVFoundation으로 읽던 것을 직접 읽음
    /// flac·ogg·opus: Vorbis 주석과 그림 블록, m4a·mp4: iTunes 메타데이터(ilst)
    sealed class FileTags
    {
        /// 이름은 소문자. title, artist, album, lyrics, replaygain_track_gain 등
        public Dictionary<string, string> Text = new Dictionary<string, string>();
        public byte[] Picture;

        public string Get(string key) => Text.TryGetValue(key, out string v) ? v : null;
    }

    static class TagReader
    {
        public static FileTags Read(string path)
        {
            try
            {
                using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
                {
                    var head = new byte[12];
                    if (fs.Read(head, 0, 12) < 12) return null;
                    fs.Position = 0;
                    if (head[0] == 'f' && head[1] == 'L' && head[2] == 'a' && head[3] == 'C') return Flac(fs);
                    if (head[0] == 'O' && head[1] == 'g' && head[2] == 'g' && head[3] == 'S') return Ogg(fs);
                    if (head[4] == 'f' && head[5] == 't' && head[6] == 'y' && head[7] == 'p') return Mp4(fs);
                    // ID3가 앞에 붙은 flac
                    if (head[0] == 'I' && head[1] == 'D' && head[2] == '3')
                    {
                        int size = (head[6] & 0x7F) << 21 | (head[7] & 0x7F) << 14 | (head[8] & 0x7F) << 7 | (head[9] & 0x7F);
                        fs.Position = 10 + size;
                        var m = new byte[4];
                        if (fs.Read(m, 0, 4) == 4 && m[0] == 'f' && m[1] == 'L' && m[2] == 'a' && m[3] == 'C')
                        {
                            fs.Position = 10 + size;
                            return Flac(fs);
                        }
                    }
                    return null;
                }
            }
            catch { return null; }
        }

        static byte[] ReadExact(Stream s, int n)
        {
            var b = new byte[n];
            int got = 0;
            while (got < n)
            {
                int r = s.Read(b, got, n - got);
                if (r <= 0) throw new EndOfStreamException();
                got += r;
            }
            return b;
        }

        static uint BE(byte[] b, int o) => (uint)(b[o] << 24 | b[o + 1] << 16 | b[o + 2] << 8 | b[o + 3]);
        static uint LE(byte[] b, int o) => (uint)(b[o] | b[o + 1] << 8 | b[o + 2] << 16 | b[o + 3] << 24);

        // MARK: FLAC

        static FileTags Flac(Stream s)
        {
            var tags = new FileTags();
            s.Position += 4;
            bool last = false;
            while (!last)
            {
                var h = ReadExact(s, 4);
                last = (h[0] & 0x80) != 0;
                int type = h[0] & 0x7F;
                int len = h[1] << 16 | h[2] << 8 | h[3];
                long next = s.Position + len;
                if (type == 4) VorbisComments(ReadExact(s, len), 0, tags);
                else if (type == 6 && tags.Picture == null) tags.Picture = PictureBlock(ReadExact(s, len), 0);
                s.Position = next;
            }
            return tags;
        }

        /// Vorbis 주석: 길이·제조사 문자열, 개수, "NAME=값" 목록(모두 리틀 엔디언)
        static void VorbisComments(byte[] b, int o, FileTags tags)
        {
            int vendor = (int)LE(b, o);
            o += 4 + vendor;
            int count = (int)LE(b, o);
            o += 4;
            for (int i = 0; i < count && o + 4 <= b.Length; i++)
            {
                int len = (int)LE(b, o);
                o += 4;
                if (len < 0 || o + len > b.Length) break;
                string c = Encoding.UTF8.GetString(b, o, len);
                o += len;
                int eq = c.IndexOf('=');
                if (eq <= 0) continue;
                string key = c.Substring(0, eq).ToLowerInvariant();
                string val = c.Substring(eq + 1);
                if (key == "metadata_block_picture" && tags.Picture == null)
                {
                    try { tags.Picture = PictureBlock(Convert.FromBase64String(val), 0); } catch { }
                    continue;
                }
                if (!tags.Text.ContainsKey(key)) tags.Text[key] = val;
            }
        }

        /// FLAC 그림 블록: 종류, MIME, 설명, 크기 정보, 그림 데이터
        static byte[] PictureBlock(byte[] b, int o)
        {
            o += 4;
            int mime = (int)BE(b, o); o += 4 + mime;
            int desc = (int)BE(b, o); o += 4 + desc;
            o += 16;
            int len = (int)BE(b, o); o += 4;
            if (len <= 0 || o + len > b.Length) return null;
            var pic = new byte[len];
            Array.Copy(b, o, pic, 0, len);
            return pic;
        }

        // MARK: Ogg (Vorbis·Opus)

        /// 첫 몇 페이지에서 주석 패킷을 이어 붙여 읽음
        static FileTags Ogg(Stream s)
        {
            var tags = new FileTags();
            var packet = new MemoryStream();
            int packetNo = 0;
            for (int page = 0; page < 64 && packetNo < 2; page++)
            {
                var h = ReadExact(s, 27);
                if (h[0] != 'O' || h[1] != 'g' || h[2] != 'g' || h[3] != 'S') break;
                int segs = h[26];
                var lacing = ReadExact(s, segs);
                foreach (byte l in lacing)
                {
                    var seg = ReadExact(s, l);
                    packet.Write(seg, 0, l);
                    if (l < 255)
                    {
                        if (packetNo == 1)
                        {
                            var p = packet.ToArray();
                            if (p.Length > 7 && p[0] == 3 && Encoding.ASCII.GetString(p, 1, 6) == "vorbis") VorbisComments(p, 7, tags);
                            else if (p.Length > 8 && Encoding.ASCII.GetString(p, 0, 8) == "OpusTags") VorbisComments(p, 8, tags);
                            return tags;
                        }
                        packetNo++;
                        packet.SetLength(0);
                    }
                }
            }
            return tags;
        }

        // MARK: MP4

        static FileTags Mp4(Stream s)
        {
            var tags = new FileTags();
            long end = s.Length;
            Atoms(s, 0, end, tags, 0);
            return tags;
        }

        /// moov → udta → meta → ilst 를 따라 내려감
        static void Atoms(Stream s, long start, long end, FileTags tags, int depth)
        {
            long pos = start;
            while (pos + 8 <= end && depth < 8)
            {
                s.Position = pos;
                var h = ReadExact(s, 8);
                long size = BE(h, 0);
                string type = Encoding.GetEncoding(28591).GetString(h, 4, 4);
                long headerLen = 8;
                if (size == 1) { var x = ReadExact(s, 8); size = (long)((ulong)BE(x, 0) << 32 | BE(x, 4)); headerLen = 16; }
                else if (size == 0) size = end - pos;
                if (size < headerLen) break;
                long body = pos + headerLen, next = pos + size;
                switch (type)
                {
                    case "moov":
                    case "udta":
                        Atoms(s, body, next, tags, depth + 1);
                        break;
                    case "meta":
                        Atoms(s, body + 4, next, tags, depth + 1);  // 버전·플래그 4바이트 다음
                        break;
                    case "ilst":
                        Ilst(s, body, next, tags);
                        break;
                }
                pos = next;
            }
        }

        static void Ilst(Stream s, long start, long end, FileTags tags)
        {
            long pos = start;
            var latin = Encoding.GetEncoding(28591);
            while (pos + 8 <= end)
            {
                s.Position = pos;
                var h = ReadExact(s, 8);
                long size = BE(h, 0);
                if (size < 8 || pos + size > end) break;
                string type = latin.GetString(h, 4, 4);
                var item = ReadExact(s, (int)Math.Min(size - 8, 64 * 1024 * 1024));
                string mean = null, name = null;
                byte[] data = null;
                int dataType = 0;
                int o = 0;
                while (o + 8 <= item.Length)
                {
                    int len = (int)BE(item, o);
                    if (len < 8 || o + len > item.Length) break;
                    string t = latin.GetString(item, o + 4, 4);
                    if (t == "data" && data == null && len >= 16)
                    {
                        dataType = (int)(BE(item, o + 8) & 0xFFFFFF);
                        data = new byte[len - 16];
                        Array.Copy(item, o + 16, data, 0, len - 16);
                    }
                    else if (t == "mean" && len > 12) mean = Encoding.UTF8.GetString(item, o + 12, len - 12);
                    else if (t == "name" && len > 12) name = Encoding.UTF8.GetString(item, o + 12, len - 12);
                    o += len;
                }
                if (data != null)
                {
                    string key = null;
                    switch (type)
                    {
                        case "©nam": key = "title"; break;
                        case "©ART": key = "artist"; break;
                        case "©alb": key = "album"; break;
                        case "©lyr": key = "lyrics"; break;
                        case "©day": key = "date"; break;
                        case "----": key = name?.ToLowerInvariant(); break;  // 예: com.apple.iTunes / replaygain_track_gain
                        case "covr":
                            if (tags.Picture == null) tags.Picture = data;
                            break;
                    }
                    if (key != null && (dataType == 1 || dataType == 0) && !tags.Text.ContainsKey(key))
                        tags.Text[key] = Encoding.UTF8.GetString(data);
                    _ = mean;
                }
                pos += size;
            }
        }
    }
}
