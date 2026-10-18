Add-Type -AssemblyName System.Drawing

$srcPath = "C:\Users\USER\.gemini\antigravity-ide\brain\bad0b757-4404-43de-9085-a1f889bf11f1\.user_uploaded\media_1792294978520.jpg"
$srcBmp = [System.Drawing.Bitmap]::FromFile($srcPath)

# Background color #19444A
$bgColor = [System.Drawing.Color]::FromArgb(25, 68, 74)

# Emblem bounds in source:
# Emblem is centered at X=512, Y=238, radius ~140
$emblemRect = New-Object System.Drawing.Rectangle(340, 95, 344, 285)

# 1. Generate square app icon (512x512)
$icon512 = New-Object System.Drawing.Bitmap(512, 512)
$g = [System.Drawing.Graphics]::FromImage($icon512)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.Clear($bgColor)

# Draw emblem centered with comfortable padding (e.g. 400x331 or proportional)
$destW = 400
$destH = [int]($emblemRect.Height * ($destW / $emblemRect.Width))
$destX = [int]((512 - $destW) / 2)
$destY = [int]((512 - $destH) / 2)

$g.DrawImage($srcBmp, (New-Object System.Drawing.Rectangle($destX, $destY, $destW, $destH)), $emblemRect, [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose()

# Create output directories
$iconDir = "c:\Users\USER\OneDrive\Desktop\Recipe app\assets\icon"
if (-not (Test-Path $iconDir)) { New-Item -ItemType Directory -Force -Path $iconDir | Out-Null }

$icon512.Save("$iconDir\app_icon.png", [System.Drawing.Imaging.ImageFormat]::Png)

# Save full logo to assets/icon/dishcraft_logo.png
$srcBmp.Save("$iconDir\dishcraft_logo.png", [System.Drawing.Imaging.ImageFormat]::Png)

# Helper function to generate resized launcher icons
function Save-Resized($targetPath, $size) {
    $parent = Split-Path -Parent $targetPath
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g2 = [System.Drawing.Graphics]::FromImage($bmp)
    $g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g2.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g2.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g2.DrawImage($icon512, 0, 0, $size, $size)
    $g2.Dispose()
    
    $bmp.Save($targetPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output "Generated $targetPath ($size x $size)"
}

$resDir = "c:\Users\USER\OneDrive\Desktop\Recipe app\android\app\src\main\res"
Save-Resized "$resDir\mipmap-mdpi\ic_launcher.png" 48
Save-Resized "$resDir\mipmap-hdpi\ic_launcher.png" 72
Save-Resized "$resDir\mipmap-xhdpi\ic_launcher.png" 96
Save-Resized "$resDir\mipmap-xxhdpi\ic_launcher.png" 144
Save-Resized "$resDir\mipmap-xxxhdpi\ic_launcher.png" 192

$icon512.Dispose()
$srcBmp.Dispose()
Write-Output "App icons generated successfully!"
