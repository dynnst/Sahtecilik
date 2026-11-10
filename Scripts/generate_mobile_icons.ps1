# Generate high-quality Android launcher icons from master image
Add-Type -AssemblyName System.Drawing

$sourcePath = "C:\Users\fb\.gemini\antigravity\brain\ed4eb0c7-ce9b-4122-ad62-8ef01bee0d54\cezam_border_inspector_icon_1794337303111.jpg"

if (-not (Test-Path $sourcePath)) {
    Write-Error "Source image not found: $sourcePath"
    exit 1
}

$srcImg = [System.Drawing.Bitmap]::FromFile($sourcePath)

function Resize-Image {
    param(
        [System.Drawing.Bitmap]$source,
        [int]$width,
        [int]$height,
        [string]$outputPath,
        [bool]$makeRound = $false
    )

    $destBmp = New-Object System.Drawing.Bitmap($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($destBmp)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

    if ($makeRound) {
        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        $path.AddEllipse(0, 0, $width, $height)
        $graphics.SetClip($path)
    }

    $graphics.DrawImage($source, 0, 0, $width, $height)
    $graphics.Dispose()

    $dir = Split-Path -Parent $outputPath
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    $destBmp.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $destBmp.Dispose()
    Write-Host "Generated: $outputPath ($width x $height)"
}

# Target app paths
$targets = @(
    @{
        Name = "cezam_calculator";
        AssetPath = "C:\Users\fb\source\repos\GZPCEZA\mobile\cezam_calculator\assets\img\app_logo.png";
        ResDir = "C:\Users\fb\source\repos\GZPCEZA\mobile\cezam_calculator\android\app\src\main\res";
    },
    @{
        Name = "sahtecilik_mobile";
        AssetPath = "C:\Users\fb\source\repos\Sahtecilik\mobile\sahtecilik_mobile\assets\img\app_logo.png";
        ResDir = "C:\Users\fb\source\repos\Sahtecilik\mobile\sahtecilik_mobile\android\app\src\main\res";
    }
)

$densities = @(
    @{ Folder = "mipmap-mdpi"; Size = 48; Foreground = 108 },
    @{ Folder = "mipmap-hdpi"; Size = 72; Foreground = 162 },
    @{ Folder = "mipmap-xhdpi"; Size = 96; Foreground = 216 },
    @{ Folder = "mipmap-xxhdpi"; Size = 144; Foreground = 324 },
    @{ Folder = "mipmap-xxxhdpi"; Size = 192; Foreground = 432 }
)

foreach ($target in $targets) {
    Write-Host "`nProcessing $($target.Name)..." -ForegroundColor Cyan

    # 1. Master asset logo (512x512)
    Resize-Image -source $srcImg -width 512 -height 512 -outputPath $target.AssetPath

    # 2. Android launcher icons
    foreach ($d in $densities) {
        $outDir = Join-Path $target.ResDir $d.Folder
        
        # Standard launcher icon
        $launcherPath = Join-Path $outDir "ic_launcher.png"
        Resize-Image -source $srcImg -width $d.Size -height $d.Size -outputPath $launcherPath

        # Round launcher icon
        $roundPath = Join-Path $outDir "ic_launcher_round.png"
        Resize-Image -source $srcImg -width $d.Size -height $d.Size -outputPath $roundPath -makeRound $true

        # Adaptive icon foreground
        $fgPath = Join-Path $outDir "ic_launcher_foreground.png"
        Resize-Image -source $srcImg -width $d.Foreground -height $d.Foreground -outputPath $fgPath
    }
}

$srcImg.Dispose()
Write-Host "`nAll icons generated successfully!" -ForegroundColor Green
