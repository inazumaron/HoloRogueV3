# Draws placeholder tilesets for terrains that have no art yet (Hills, City).
# Output matches the hand-made sheets: 768x512, 64px tiles in row 0, obstacles with transparent
# backgrounds from y=192 down. Seeded, so reruns give identical images.
# Usage (from the repo root):  powershell -ExecutionPolicy Bypass -File tools/placeholder_tilesets.ps1
param([string]$OutDir = "$PSScriptRoot/../godot-file/Assets/Tilesets")

Add-Type -AssemblyName System.Drawing
$src = @"
using System; using System.Drawing; using System.Drawing.Drawing2D;
public class Painter {
  public Bitmap B; public Graphics G; Random R;
  public Painter(int seed) { B = new Bitmap(768, 512); G = Graphics.FromImage(B); G.SmoothingMode = SmoothingMode.None; G.Clear(Color.Transparent); R = new Random(seed); }
  public static Color C(int r, int g, int b) { return Color.FromArgb(r, g, b); }
  public static Color Shade(Color c, int d) { return Color.FromArgb(Clamp(c.R + d), Clamp(c.G + d), Clamp(c.B + d)); }
  static int Clamp(int v) { return Math.Max(0, Math.Min(255, v)); }
  public void Rect(int x, int y, int w, int h, Color c) { using (var b = new SolidBrush(c)) G.FillRectangle(b, x, y, w, h); }
  public void Ell(int x, int y, int w, int h, Color c) { using (var b = new SolidBrush(c)) G.FillEllipse(b, x, y, w, h); }
  public void Outline(int x, int y, int w, int h, Color c) { using (var p = new Pen(c, 2)) G.DrawRectangle(p, x + 1, y + 1, w - 2, h - 2); }
  public void EllOutline(int x, int y, int w, int h, Color c) { using (var p = new Pen(c, 2)) G.DrawEllipse(p, x + 1, y + 1, w - 2, h - 2); }
  // 2px "pixel" grain over an area
  public void Grain(int x, int y, int w, int h, Color baseC, int spread, double density) {
    for (int py = y; py < y + h; py += 2) for (int px = x; px < x + w; px += 2)
      if (R.NextDouble() < density) Rect(px, py, 2, 2, Shade(baseC, R.Next(-spread, spread + 1)));
  }
  public int Next(int a, int b) { return R.Next(a, b); }
  public void Save(string path) { B.Save(path, System.Drawing.Imaging.ImageFormat.Png); }
}
"@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing

function New-Hills($path) {
  $p = [Painter]::new(11)
  $grass = [Painter]::C(104, 168, 76)
  # (0..3,0) floor: grass with speckles, tufts, flowers
  for ($i = 0; $i -lt 4; $i++) {
    $x = $i * 64
    $p.Rect($x, 0, 64, 64, $grass); $p.Grain($x, 0, 64, 64, $grass, 14, 0.35)
    for ($t = 0; $t -lt 3 + $i; $t++) { $tx = $x + $p.Next(4, 56); $ty = $p.Next(6, 56); $p.Rect($tx, $ty, 2, 6, [Painter]::Shade($grass, -40)); $p.Rect($tx + 3, $ty + 2, 2, 4, [Painter]::Shade($grass, -30)) }
    if ($i -ge 2) { for ($f = 0; $f -lt 3; $f++) { $p.Rect($x + $p.Next(4, 58), $p.Next(4, 58), 4, 4, [Painter]::C(240, 230, 120)) } }
  }
  # (4..7,0) wall face: dirt cliff with a grass lip
  $dirt = [Painter]::C(150, 108, 70)
  for ($i = 4; $i -lt 8; $i++) {
    $x = $i * 64
    $p.Rect($x, 0, 64, 64, $dirt); $p.Grain($x, 12, 64, 52, $dirt, 18, 0.45)
    for ($s = 0; $s -lt 4; $s++) { $p.Rect($x + $p.Next(2, 50), $p.Next(20, 56), $p.Next(8, 14), 2, [Painter]::Shade($dirt, -35)) }
    $p.Rect($x, 0, 64, 12, [Painter]::Shade($grass, -10)); $p.Grain($x, 0, 64, 12, $grass, 16, 0.5)
    for ($d = 0; $d -lt 64; $d += 6) { $p.Rect($x + $d, 12, 4, $p.Next(2, 7), [Painter]::Shade($grass, -25)) }
  }
  # (8,0) wall top: dense dark hedge
  $hedge = [Painter]::C(56, 110, 52)
  $p.Rect(512, 0, 64, 64, $hedge); $p.Grain(512, 0, 64, 64, $hedge, 20, 0.6)
  for ($l = 0; $l -lt 10; $l++) { $p.Ell(512 + $p.Next(0, 52), $p.Next(0, 52), 12, 10, [Painter]::Shade($hedge, $p.Next(-15, 20))) }

  # Obstacles (transparent background), from y=192
  $ink = [Painter]::C(40, 40, 40)
  $rock = [Painter]::C(140, 140, 132)
  $p.Ell(0, 196, 32, 28, $rock); $p.Grain(4, 200, 24, 20, $rock, 18, 0.3); $p.EllOutline(0, 196, 32, 28, $ink)              # small rock   (0,196,32,28)
  $p.Ell(64, 192, 56, 44, $rock); $p.Grain(70, 198, 44, 32, $rock, 18, 0.3); $p.EllOutline(64, 192, 56, 44, $ink)           # big rock     (64,192,56,44)
  $bush = [Painter]::C(70, 140, 60)
  $p.Ell(128, 196, 48, 40, $bush); $p.Grain(134, 200, 36, 30, $bush, 20, 0.5); $p.EllOutline(128, 196, 48, 40, $ink)        # bush         (128,196,48,40)
  $hay = [Painter]::C(222, 190, 96)
  $p.Ell(192, 192, 56, 52, $hay); for ($h = 0; $h -lt 14; $h++) { $p.Rect(196 + $p.Next(0, 44), 198 + $p.Next(0, 40), 6, 2, [Painter]::Shade($hay, -40)) }; $p.EllOutline(192, 192, 56, 52, $ink)  # haystack (192,192,56,52)
  $wood = [Painter]::C(150, 100, 60)
  $p.Rect(256, 200, 64, 6, $wood); $p.Rect(256, 212, 64, 6, $wood); foreach ($fx in 258, 286, 312) { $p.Rect($fx, 194, 6, 26, [Painter]::Shade($wood, -20)) }  # fence (256,194,64,26)
  $p.Ell(336, 196, 36, 32, $wood); $p.Ell(340, 198, 28, 12, [Painter]::C(196, 160, 110)); $p.EllOutline(336, 196, 36, 32, $ink)  # stump (336,196,36,32)
  $p.Save($path)
}

function New-City($path) {
  $p = [Painter]::new(23)
  $mortar = [Painter]::C(92, 92, 98)
  # (0..3,0) floor: cobblestones
  for ($i = 0; $i -lt 4; $i++) {
    $x = $i * 64
    $p.Rect($x, 0, 64, 64, $mortar)
    for ($row = 0; $row -lt 4; $row++) {
      $off = if ($row % 2 -eq 0) { 0 } else { -8 }
      for ($col = 0; $col -lt 5; $col++) {
        $sx = $x + $off + $col * 16; $sy = $row * 16
        $stone = [Painter]::Shade([Painter]::C(150, 150, 156), $p.Next(-20, 16))
        $p.Rect([Math]::Max($x, $sx + 1), $sy + 1, [Math]::Min(14, $x + 64 - ($sx + 1)), 14, $stone)
      }
    }
    $p.Grain($x, 0, 64, 64, [Painter]::C(140, 140, 146), 10, 0.08)
  }
  # (4..7,0) wall face: brick facade, two with windows
  $brick = [Painter]::C(160, 82, 64)
  for ($i = 4; $i -lt 8; $i++) {
    $x = $i * 64
    $p.Rect($x, 0, 64, 64, [Painter]::C(110, 70, 60))
    for ($row = 0; $row -lt 8; $row++) {
      $off = if ($row % 2 -eq 0) { 0 } else { -8 }
      for ($col = 0; $col -lt 5; $col++) {
        $bx = $x + $off + $col * 16
        $p.Rect([Math]::Max($x, $bx + 1), $row * 8 + 1, [Math]::Min(14, $x + 64 - ($bx + 1)), 6, [Painter]::Shade($brick, $p.Next(-18, 14)))
      }
    }
    if ($i -eq 5 -or $i -eq 7) {
      $p.Rect($x + 18, 14, 28, 30, [Painter]::C(60, 50, 44)); $p.Rect($x + 20, 16, 24, 26, [Painter]::C(250, 220, 140))
      $p.Rect($x + 31, 16, 2, 26, [Painter]::C(60, 50, 44)); $p.Rect($x + 20, 28, 24, 2, [Painter]::C(60, 50, 44)); $p.Rect($x + 16, 44, 32, 4, [Painter]::C(200, 200, 200))
    }
  }
  # (8,0) wall top: roof shingles
  $roof = [Painter]::C(70, 74, 92)
  $p.Rect(512, 0, 64, 64, $roof)
  for ($row = 0; $row -lt 8; $row++) { for ($col = 0; $col -lt 9; $col++) { $off = if ($row % 2) { 4 } else { 0 }; $p.Rect(512 + $col * 8 + $off - 4, $row * 8, 7, 7, [Painter]::Shade($roof, $p.Next(-12, 16))) } }

  # Obstacles (transparent background), from y=192
  $ink = [Painter]::C(40, 36, 34)
  $crate = [Painter]::C(176, 128, 74)
  $p.Rect(0, 192, 32, 32, $crate); $p.Outline(0, 192, 32, 32, $ink); $p.Rect(2, 207, 28, 2, $ink); $p.Rect(15, 194, 2, 28, $ink)   # crate (0,192,32,32)
  $barrel = [Painter]::C(140, 90, 56)
  $p.Ell(64, 192, 28, 34, $barrel); $p.Rect(64, 200, 28, 3, $ink); $p.Rect(64, 216, 28, 3, $ink); $p.EllOutline(64, 192, 28, 34, $ink)  # barrel (64,192,28,34)
  $p.Rect(128, 192, 40, 28, $crate); $p.Rect(132, 220, 32, 28, [Painter]::Shade($crate, -15)); $p.Outline(128, 192, 40, 28, $ink); $p.Outline(132, 220, 32, 28, $ink)  # crate stack (128,192,40,56)
  $bench = [Painter]::C(120, 84, 56)
  $p.Rect(192, 196, 56, 8, $bench); $p.Rect(192, 206, 56, 8, $bench); $p.Rect(196, 214, 4, 8, $ink); $p.Rect(240, 214, 4, 8, $ink)  # bench (192,196,56,26)
  $p.Rect(262, 200, 4, 56, [Painter]::C(50, 50, 56)); $p.Rect(256, 192, 16, 12, [Painter]::C(250, 220, 120)); $p.Outline(256, 192, 16, 12, $ink); $p.Rect(258, 254, 12, 4, $ink)  # lamp post (256,192,16,66)
  $p.Rect(288, 196, 64, 32, $crate); $p.Outline(288, 196, 64, 32, $ink); $p.Ell(292, 222, 16, 16, $ink); $p.Ell(332, 222, 16, 16, $ink)  # cart (288,196,64,42)
  $p.Rect(368, 200, 48, 28, [Painter]::C(120, 120, 124)); $p.Outline(368, 200, 48, 28, $ink); $p.Ell(372, 192, 40, 14, [Painter]::C(80, 150, 70))  # planter (368,192,48,36)
  $p.Save($path)
}

New-Item -ItemType Directory -Force $OutDir | Out-Null
New-Hills (Join-Path $OutDir "w_hills_ts.png")
New-City (Join-Path $OutDir "w_city_ts.png")
"Wrote w_hills_ts.png and w_city_ts.png to $OutDir"
