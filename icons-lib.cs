using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class Ico {
  [ComImport, Guid("bcc18b79-ba16-442f-80c4-8a59c30c463b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IShellItemImageFactory { [PreserveSig] int GetImage(SIZE size, int flags, out IntPtr phbm); }
  [StructLayout(LayoutKind.Sequential)] struct SIZE { public int cx, cy; }
  [DllImport("shell32.dll", CharSet=CharSet.Unicode, PreserveSig=false)]
  static extern void SHCreateItemFromParsingName(string path, IntPtr pbc, [MarshalAs(UnmanagedType.LPStruct)] Guid riid, out IShellItemImageFactory ppv);
  [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr h);
  public static void Save(string path, string png, int px) {
    IShellItemImageFactory f; SHCreateItemFromParsingName(path, IntPtr.Zero, typeof(IShellItemImageFactory).GUID, out f);
    IntPtr hbm; int hr = f.GetImage(new SIZE{cx=px, cy=px}, 0x1 /*BIGGERSIZEOK*/ | 0x4 /*ICONONLY*/, out hbm);
    if (hr != 0) throw new Exception("GetImage 0x" + hr.ToString("X"));
    try {
      // keep alpha: copy raw 32bpp bits instead of Image.FromHbitmap (which drops alpha)
      var src = Image.FromHbitmap(hbm); var w = src.Width; var h = src.Height; src.Dispose();
      var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
      BITMAP bm; GetObject(hbm, Marshal.SizeOf(typeof(BITMAP)), out bm);
      var data = bmp.LockBits(new Rectangle(0,0,w,h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
      var buf = new byte[w*h*4]; Marshal.Copy(bm.bmBits, buf, 0, buf.Length);
      // DIB is bottom-up when height positive
      for (int y = 0; y < h; y++) Marshal.Copy(buf, (h-1-y)*w*4, data.Scan0 + y*data.Stride, w*4);
      bmp.UnlockBits(data); bmp.Save(png, ImageFormat.Png); bmp.Dispose();
    } finally { DeleteObject(hbm); }
  }
  [StructLayout(LayoutKind.Sequential)] struct BITMAP { public int bmType, bmWidth, bmHeight, bmWidthBytes; public ushort bmPlanes, bmBitsPixel; public IntPtr bmBits; }
  [DllImport("gdi32.dll")] static extern int GetObject(IntPtr h, int c, out BITMAP bm);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern uint PrivateExtractIcons(string f, int i, int cx, int cy, IntPtr[] h, uint[] id, uint n, uint fl);
  [DllImport("user32.dll")] static extern bool DestroyIcon(IntPtr h);
  // Fallback when the shell returns a small icon inside a 256px frame: pull the biggest icon from the exe itself.
  public static bool FromExe(string exe, string png) {
    var h = new IntPtr[1]; var id = new uint[1];
    if (PrivateExtractIcons(exe, 0, 256, 256, h, id, 1, 0) == 0 || h[0] == IntPtr.Zero) return false;
    try { using (var ic = Icon.FromHandle(h[0])) using (var b = ic.ToBitmap()) b.Save(png, ImageFormat.Png); return true; }
    finally { DestroyIcon(h[0]); }
  }
  public static bool Framed(string png) { using (var b = new Bitmap(png)) { int w = b.Width, h = b.Height; int a = b.GetPixel(4, 4).A, z = b.GetPixel(w - 5, h - 5).A; return a > 5 && a < 100 && z > 5 && z < 100 && b.GetPixel(w * 16 / 100, h / 2).A == 0; } }
}
