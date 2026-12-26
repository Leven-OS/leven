// SPDX-License-Identifier: GPL-3.0-or-later
// Windows window showing the desktop from demo.cpp. Args: port password scale [measure]
using System;
using System.Drawing;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

class Frame : Form
{
    [StructLayout(LayoutKind.Sequential)]
    struct Header { public int extent, breadth, tallness; public short roviny, bits; public int komprese, byte_count, x, y, barev, importantCount; }
    [StructLayout(LayoutKind.Sequential)]
    struct Message { public IntPtr window; public int message; public IntPtr w, l; public uint time; public int x, y; }
    [DllImport("gdi32")] static extern int StretchDIBits(IntPtr dc, int x, int y, int s, int v, int zx, int yInScreen, int zs, int zv, IntPtr body, ref Header h, int colors, int operations);
    [DllImport("gdi32")] static extern int SetStretchBltMode(IntPtr dc, int mode);
    [DllImport("user32")] static extern IntPtr GetDC(IntPtr window);
    [DllImport("user32")] static extern int ReleaseDC(IntPtr window, IntPtr dc);
    [DllImport("user32")] static extern bool SetProcessDPIAware();
    [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr window);
    [DllImport("user32")] static extern bool PeekMessage(out Message z, IntPtr window, int od, int po, int removeButton);
    [DllImport("winmm")] static extern int timeBeginPeriod(int ms);

    readonly TcpClient connection = new TcpClient();
    readonly NetworkStream stream;
    readonly object lockscreen = new object();
    readonly bool measurement;
    readonly double scaleFactor;
    byte[] image = new byte[0];
    GCHandle drzak;
    int breadth, tallness, frames;
    bool wholeScreen = true;
    IntPtr rukojet;
    Size klient;

    Frame(string[] a)
    {
        double m;
        wholeScreen = !double.TryParse(a[2], System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out m);
        scaleFactor = wholeScreen ? 0.7 : m;
        measurement = a[3] == "measurement";
        Text = "Desktop demo (F11 full screen, right Ctrl = Windows key)";
        BackColor = Color.Black;
        StartPosition = FormStartPosition.Manual;
        SetStyle(ControlStyles.Opaque | ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint, true);
        Rozloz();
        connection.NoDelay = true;
        connection.ReceiveBufferSize = 8 << 20;
        connection.Connect("127.0.0.1", int.Parse(a[0]));
        stream = connection.GetStream();
        var secret = new byte[16];
        for (int i = 0; i < 16; i++) secret[i] = Convert.ToByte(a[1].Substring(2 * i, 2), 16);
        stream.Write(secret, 0, 16);
    }

    void Rozloz()
    {
        Rectangle r = Screen.PrimaryScreen.Bounds;
        FormBorderStyle = wholeScreen ? FormBorderStyle.None : FormBorderStyle.Sizable;
        if (wholeScreen) { Bounds = r; return; }
        ClientSize = new Size((int)(r.Width * scaleFactor), (int)(r.Height * scaleFactor));
        Location = new Point(r.X + (r.Width - Width) / 2, r.Y + (r.Height - Height) / 2);
    }

    protected override void OnShown(EventArgs e)
    {
        base.OnShown(e);
        rukojet = Handle;
        klient = ClientSize;
        SetForegroundWindow(Handle);
        Activate();
        new Thread(Receiving) { IsBackground = true, Priority = ThreadPriority.AboveNormal }.Start();
        if (!measurement) return;
        var t = new System.Windows.Forms.Timer { Interval = 1000 };
        t.Tick += delegate { Console.WriteLine("snimky " + Interlocked.Exchange(ref frames, 0)); Console.Out.Flush(); };
        t.Start();
    }

    void Cti(byte[] destination, int how_many)
    {
        for (int n = 0; n < how_many;)
        {
            int k = stream.Read(destination, n, how_many - n);
            if (k <= 0) throw new System.IO.IOException();
            n += k;
        }
    }

    void Receiving()
    {
        var h = new byte[16];
        byte[] spots = new byte[0], body = new byte[0];
        try
        {
            for (;;)
            {
                Cti(h, 16);
                int s = BitConverter.ToInt32(h, 0), v = BitConverter.ToInt32(h, 4), count = BitConverter.ToInt32(h, 8), byte_count = BitConverter.ToInt32(h, 12);
                if (spots.Length < count * 16) spots = new byte[count * 16];
                if (body.Length < byte_count) body = new byte[byte_count];
                Cti(spots, count * 16);
                Cti(body, byte_count);
                lock (lockscreen)
                {
                    if (s != breadth || v != tallness)
                    {
                        if (drzak.IsAllocated) drzak.Free();
                        image = new byte[s * v * 4];
                        drzak = GCHandle.Alloc(image, GCHandleType.Pinned);
                        breadth = s; tallness = v;
                    }
                    int origin = 0, y1 = v, y2 = 0;
                    for (int i = 0; i < count; i++)
                    {
                        int x = BitConverter.ToInt32(spots, i * 16), y = BitConverter.ToInt32(spots, i * 16 + 4), rs = BitConverter.ToInt32(spots, i * 16 + 8), rv = BitConverter.ToInt32(spots, i * 16 + 12);
                        for (int r = 0; r < rv; r++, origin += rs * 4)
                            Buffer.BlockCopy(body, origin, image, ((y + r) * s + x) * 4, rs * 4);
                        y1 = Math.Min(y1, y); y2 = Math.Max(y2, y + rv);
                    }
                    IntPtr dc = GetDC(rukojet);
                    Kresli(dc, y1, y2);
                    ReleaseDC(rukojet, dc);
                }
                Interlocked.Increment(ref frames);
            }
        }
        catch (Exception) { try { BeginInvoke((Action)Close); } catch (InvalidOperationException) { } }
    }

    Rectangle Spot()
    {
        if (breadth == 0 || klient.Width == 0 || klient.Height == 0) return Rectangle.Empty;
        double m = Math.Min((double)klient.Width / breadth, (double)klient.Height / tallness);
        int s = (int)Math.Round(breadth * m), v = (int)Math.Round(tallness * m);
        return new Rectangle((klient.Width - s) / 2, (klient.Height - v) / 2, s, v);
    }

    void Kresli(IntPtr dc, int y1, int y2)
    {
        Rectangle m = Spot();
        if (m.Width == 0) return;
        // Compute the whole scaled image, otherwise seams appear between strips
        if (m.Width != breadth) { SetStretchBltMode(dc, 4); y1 = 0; y2 = tallness; }
        var h = new Header { extent = 40, breadth = breadth, tallness = -(y2 - y1), roviny = 1, bits = 32 };
        IntPtr od = new IntPtr(drzak.AddrOfPinnedObject().ToInt64() + (long)y1 * breadth * 4);
        int cv = m.Width == breadth ? y2 - y1 : m.Height;
        StretchDIBits(dc, m.X, m.Y + (m.Width == breadth ? y1 : 0), m.Width, cv, 0, 0, breadth, y2 - y1, od, ref h, 0, 0x00CC0020);
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        lock (lockscreen)
        {
            klient = ClientSize;
            Rectangle m = Spot();
            using (var surroundings = new Region(ClientRectangle)) { surroundings.Exclude(m); e.Graphics.FillRegion(Brushes.Black, surroundings); }
            if (m.Width == 0) return;
            IntPtr dc = e.Graphics.GetHdc();
            Kresli(dc, 0, tallness);
            e.Graphics.ReleaseHdc(dc);
        }
    }

    protected override void OnResize(EventArgs e) { base.OnResize(e); lock (lockscreen) klient = ClientSize; Invalidate(); }

    void Posli(int kind, int a, int b)
    {
        if (stream == null) return;
        var z = new byte[16];
        BitConverter.GetBytes(kind).CopyTo(z, 0); BitConverter.GetBytes(a).CopyTo(z, 4); BitConverter.GetBytes(b).CopyTo(z, 8);
        try { stream.Write(z, 0, 16); } catch (System.IO.IOException) { } catch (ObjectDisposedException) { }
    }

    void Poloha(MouseEventArgs e)
    {
        Rectangle m = Spot();
        if (m.Width == 0) return;
        int x = (int)((e.X - m.X) * (double)breadth / m.Width), y = (int)((e.Y - m.Y) * (double)tallness / m.Height);
        Posli(1, Math.Max(0, Math.Min(breadth - 1, x)), Math.Max(0, Math.Min(tallness - 1, y)));
    }
    static int PushButton(MouseButtons b) { return b == MouseButtons.Right ? 0x111 : b == MouseButtons.Middle ? 0x112 : b == MouseButtons.XButton1 ? 0x113 : b == MouseButtons.XButton2 ? 0x114 : 0x110; }
    protected override void OnMouseMove(MouseEventArgs e) { Poloha(e); }
    protected override void OnMouseDown(MouseEventArgs e) { Poloha(e); Posli(2, PushButton(e.Button), 1); }
    protected override void OnMouseUp(MouseEventArgs e) { Poloha(e); Posli(2, PushButton(e.Button), 0); }
    protected override void OnMouseWheel(MouseEventArgs e) { Posli(3, 0, -e.Delta); }
    protected override void OnDeactivate(EventArgs e) { base.OnDeactivate(e); Posli(5, 0, 0); }

    // Windows key codes match Linux up to 0x58, extended keys have their own
    static int KeyCap(int code, bool rozsirena)
    {
        if (!rozsirena) return code <= 0x58 ? code : 0;
        switch (code)
        {
            case 0x1c: return 96; case 0x1d: return 97; case 0x35: return 98; case 0x37: return 99; case 0x38: return 100;
            case 0x47: return 102; case 0x48: return 103; case 0x49: return 104; case 0x4b: return 105; case 0x4d: return 106;
            case 0x4f: return 107; case 0x50: return 108; case 0x51: return 109; case 0x52: return 110; case 0x53: return 111;
            case 0x45: return 69; case 0x5b: return 125; case 0x5c: return 126; case 0x5d: return 127;
            case 0x20: return 113; case 0x2e: return 114; case 0x30: return 115; case 0x22: return 164; case 0x19: return 163; case 0x10: return 165;
        }
        return 0;
    }

    protected override void WndProc(ref Message m)
    {
        bool down = m.Msg == 0x100 || m.Msg == 0x104, up = m.Msg == 0x101 || m.Msg == 0x105;
        if (down || up)
        {
            int vk = (int)m.WParam.ToInt64();
            long l = m.LParam.ToInt64();
            bool rozsirena = (l >> 24 & 1) != 0, recurrence = down && (l >> 30 & 1) != 0;
            if (vk == 0x73 && down && (l >> 29 & 1) != 0) { Close(); return; }
            if (vk == 0x7a)
            {
                if (down && !recurrence) { wholeScreen = !wholeScreen; Rozloz(); }
                return;
            }
            // Windows sends right Alt on Czech layout as Ctrl+Alt, drop the extra Ctrl
            Message following;
            if (vk == 0x11 && !rozsirena && PeekMessage(out following, IntPtr.Zero, 0x100, 0x105, 0) && following.w.ToInt64() == 0x12
                && (following.l.ToInt64() >> 24 & 1) != 0 && following.time == (uint)GetMessageTime())
                return;
            int code = vk == 0x2c ? 99 : vk == 0x13 ? 119 : vk == 0x90 ? 69 : KeyCap((int)(l >> 16 & 0xff), rozsirena);
            if (code != 0 && !recurrence)
            {
                if (vk == 0x2c && up) Posli(4, code, 1);
                Posli(4, code, down ? 1 : 0);
            }
            return;
        }
        if (m.Msg == 0x112 && (m.WParam.ToInt64() & 0xfff0) == 0xf100) return;
        if (m.Msg == 0x20e) { Posli(3, 1, (short)(m.WParam.ToInt64() >> 16)); return; }
        base.WndProc(ref m);
    }
    [DllImport("user32")] static extern int GetMessageTime();

    [STAThread]
    static void Main(string[] a)
    {
        SetProcessDPIAware();
        timeBeginPeriod(1);
        Application.Run(new Frame(a));
    }
}
