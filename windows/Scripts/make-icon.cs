// 앱 아이콘(SoriAmp.ico)을 코드로 그림. Mac 판 Scripts/make-icon.swift와 같은 그림
// 사용법: make-icon.exe <출력.ico>
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

static class MakeIcon
{
    static GraphicsPath Rounded(RectangleF r, float radius)
    {
        var p = new GraphicsPath();
        float d = radius * 2;
        p.AddArc(r.X, r.Y, d, d, 180, 90);
        p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
        p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        p.CloseFigure();
        return p;
    }

    static byte[] Draw(int px)
    {
        float s = px;
        using (var bmp = new Bitmap(px, px, PixelFormat.Format32bppArgb))
        {
            using (var g = Graphics.FromImage(bmp))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                // 작은 크기에서는 여백을 줄여 잘 보이게 함
                float m = px <= 24 ? 0.02f : 0.1f;
                var body = new RectangleF(s * m, s * m, s * (1 - 2 * m), s * (1 - 2 * m));
                using (var path = Rounded(body, s * 0.18f))
                using (var b = new LinearGradientBrush(body, Color.FromArgb(69, 71, 97), Color.FromArgb(20, 20, 31), 90f))
                    g.FillPath(b, path);
                // LCD 판
                float lm = m + 0.1f;
                var lcd = new RectangleF(s * lm, s * lm, s * (1 - 2 * lm), s * (1 - 2 * lm));
                using (var path = Rounded(lcd, s * 0.06f)) g.FillPath(Brushes.Black, path);
                // 스펙트럼 막대: 아래 초록, 가운데 노랑, 위 빨강
                float[] heights = { 0.35f, 0.6f, 0.85f, 0.7f, 0.5f, 0.75f, 0.4f };
                float bw = lcd.Width / (heights.Length * 2 + 1);
                for (int i = 0; i < heights.Length; i++)
                {
                    float x = lcd.X + bw * (i * 2 + 1);
                    float full = lcd.Height * 0.76f;
                    float bottom = lcd.Bottom - lcd.Height * 0.12f;
                    var bar = new RectangleF(x, bottom - full * heights[i], bw, full * heights[i]);
                    var span = new RectangleF(x, bottom - full, bw, full);
                    using (var b = new LinearGradientBrush(span, Color.Black, Color.Black, 90f))
                    {
                        b.InterpolationColors = new ColorBlend
                        {
                            Colors = new[] { Color.FromArgb(240, 48, 15), Color.FromArgb(214, 181, 33), Color.FromArgb(26, 166, 15) },
                            Positions = new[] { 0f, 0.5f, 1f },
                        };
                        using (var path = Rounded(bar, Math.Max(0.5f, bw * 0.2f))) g.FillPath(b, path);
                    }
                }
            }
            using (var ms = new MemoryStream())
            {
                bmp.Save(ms, ImageFormat.Png);
                return ms.ToArray();
            }
        }
    }

    static void Main(string[] args)
    {
        int[] sizes = { 16, 20, 24, 32, 40, 48, 64, 128, 256 };
        var images = new List<byte[]>();
        foreach (int px in sizes) images.Add(Draw(px));
        // ICO: 머리 6바이트, 항목마다 16바이트, 그 뒤에 PNG 데이터
        using (var w = new BinaryWriter(File.Create(args[0])))
        {
            w.Write((short)0);
            w.Write((short)1);
            w.Write((short)sizes.Length);
            int offset = 6 + 16 * sizes.Length;
            for (int i = 0; i < sizes.Length; i++)
            {
                w.Write((byte)(sizes[i] >= 256 ? 0 : sizes[i]));
                w.Write((byte)(sizes[i] >= 256 ? 0 : sizes[i]));
                w.Write((byte)0);
                w.Write((byte)0);
                w.Write((short)1);
                w.Write((short)32);
                w.Write(images[i].Length);
                w.Write(offset);
                offset += images[i].Length;
            }
            foreach (var img in images) w.Write(img);
        }
    }
}
