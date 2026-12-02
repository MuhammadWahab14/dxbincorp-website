Add-Type -AssemblyName System.Drawing
# Makes 480/960/1440px versions of every photo plus assets/og-image.jpg. Run from the project: powershell -File tools\make-images.ps1
$root = Join-Path (Split-Path $PSScriptRoot) 'assets'
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
function Save-Jpeg($bmp, $path, $q) {
  $p = New-Object System.Drawing.Imaging.EncoderParameters(1)
  $p.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]$q)
  $bmp.Save($path, $codec, $p)
}
function Resize($src, $w, $h) {
  $out = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
  $g = [System.Drawing.Graphics]::FromImage($out)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $g.DrawImage($src, 0, 0, $w, $h); $g.Dispose(); return $out
}
$jobs = @(
  @{ dir = "$root\photos"; names = 'about-us','dubai-night','free-zone','freezone-aerial','mainland','offshore','why-uae' },
  @{ dir = "$root"; names = 'hero-dubai' }
)
$log = @()
foreach ($j in $jobs) { foreach ($n in $j.names) {
  $srcPath = Join-Path $j.dir "$n.jpg"
  $img = [System.Drawing.Image]::FromFile($srcPath)
  foreach ($w in 480, 960, 1440) {
    if ($w -ge ($img.Width * 0.95)) { continue }
    $h = [int][Math]::Round($img.Height * $w / $img.Width)
    $o = Resize $img $w $h
    $dst = Join-Path $j.dir "$n-$w.jpg"
    Save-Jpeg $o $dst 78; $o.Dispose()
    $log += ('{0}-{1}.jpg {2}x{3} {4}KB' -f $n, $w, $w, $h, [int]((Get-Item $dst).Length / 1KB))
  }
  $log += ('{0}.jpg (original) {1}x{2} {3}KB' -f $n, $img.Width, $img.Height, [int]((Get-Item $srcPath).Length / 1KB))
  $img.Dispose()
} }
# 1200x630 social share image from the night skyline (centre crop, skyline band)
$og = [System.Drawing.Image]::FromFile("$root\photos\dubai-night.jpg")
$cropH = [int][Math]::Round($og.Width * 630 / 1200)
$crop = New-Object System.Drawing.Bitmap($og.Width, $cropH, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$gg = [System.Drawing.Graphics]::FromImage($crop)
$gg.DrawImage($og, (New-Object System.Drawing.Rectangle(0, 0, $og.Width, $cropH)), (New-Object System.Drawing.Rectangle(0, [int](($og.Height - $cropH) * 0.55), $og.Width, $cropH)), [System.Drawing.GraphicsUnit]::Pixel)
$gg.Dispose(); $og.Dispose()
$final = Resize $crop 1200 630; $crop.Dispose()
Save-Jpeg $final "$root\og-image.jpg" 82; $final.Dispose()
$log += ('og-image.jpg 1200x630 {0}KB' -f [int]((Get-Item "$root\og-image.jpg").Length / 1KB))
$log
