$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$workspace = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "../..")).Path
$sourceDir = Join-Path $workspace "assets/third_party/gui, icons, and buttons/kenney_game-icons/PNG/White/2x"
$outputPath = Join-Path $PSScriptRoot "kenney_curated_icons_contact_sheet.png"

$items = @(
    @{ Role = "Viewers"; File = "multiplayer.png"; Note = "Two-person audience silhouette" },
    @{ Role = "Hype"; File = "star.png"; Note = "Immediate positive-energy read" },
    @{ Role = "Stamina"; File = "power.png"; Note = "Energy state; reserve exit icon for Quit" },
    @{ Role = "Controversy"; File = "warning.png"; Note = "Strong risk state at small size" },
    @{ Role = "Stream quality"; File = "signal3.png"; Note = "Four-bar signal strength" },
    @{ Role = "Donation"; File = "plus.png"; Note = "Use only beside +$ amount; warm accent" },
    @{ Role = "Current shot"; File = "video.png"; Note = "Clapperboard / framed shot" },
    @{ Role = "Moderator alert"; File = "exclamation.png"; Note = "Consequential notice without reusing risk triangle" },
    @{ Role = "Settings"; File = "gear.png"; Note = "Standard menu convention" },
    @{ Role = "Quit"; File = "exit.png"; Note = "Door/exit action" },
    @{ Role = "Optional info"; File = "information.png"; Note = "System/context notices only" }
)

$width = 1500
$rowHeight = 112
$height = 122 + ($items.Count * $rowHeight) + 28
$bitmap = New-Object System.Drawing.Bitmap($width, $height)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$graphics.Clear([System.Drawing.Color]::FromArgb(255, 11, 19, 32))

$titleFont = New-Object System.Drawing.Font("Arial", 28, [System.Drawing.FontStyle]::Bold)
$labelFont = New-Object System.Drawing.Font("Arial", 17, [System.Drawing.FontStyle]::Bold)
$bodyFont = New-Object System.Drawing.Font("Arial", 13, [System.Drawing.FontStyle]::Regular)
$smallFont = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Regular)
$cream = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 244, 239, 230))
$aqua = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 179, 242, 230))
$muted = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 151, 169, 181))
$cyanPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(100, 0, 245, 255), 1)
$cardBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 16, 32, 45))
$sampleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 20, 43, 57))

$graphics.DrawString("Kenney CC0 - curated 24HR LIVE icon set", $titleFont, $cream, 28, 22)
$graphics.DrawString("Original 100 px source, plus actual 20 px and 16 px HUD tests on Midnight Navy", $bodyFont, $muted, 30, 70)
$graphics.DrawString("ROLE", $smallFont, $aqua, 46, 104)
$graphics.DrawString("64 PX PREVIEW", $smallFont, $aqua, 350, 104)
$graphics.DrawString("20", $smallFont, $aqua, 540, 104)
$graphics.DrawString("16", $smallFont, $aqua, 630, 104)
$graphics.DrawString("SOURCE / USE NOTE", $smallFont, $aqua, 718, 104)

for ($index = 0; $index -lt $items.Count; $index++) {
    $item = $items[$index]
    $y = 122 + ($index * $rowHeight)
    $card = New-Object System.Drawing.Rectangle(28, $y, 1444, 96)
    $graphics.FillRectangle($cardBrush, $card)
    $graphics.DrawRectangle($cyanPen, $card)
    $graphics.DrawString($item.Role, $labelFont, $cream, 46, $y + 20)

    $imagePath = Join-Path $sourceDir $item.File
    $icon = [System.Drawing.Image]::FromFile($imagePath)
    $previewRect = [System.Drawing.Rectangle]::new(376, [int]($y + 16), 64, 64)
    $graphics.DrawImage($icon, $previewRect)

    $sample20 = [System.Drawing.Rectangle]::new(526, [int]($y + 32), 48, 48)
    $graphics.FillRectangle($sampleBrush, $sample20)
    $graphics.DrawImage($icon, [System.Drawing.Rectangle]::new(540, [int]($y + 46), 20, 20))

    $sample16 = [System.Drawing.Rectangle]::new(616, [int]($y + 32), 48, 48)
    $graphics.FillRectangle($sampleBrush, $sample16)
    $graphics.DrawImage($icon, [System.Drawing.Rectangle]::new(632, [int]($y + 48), 16, 16))
    $icon.Dispose()

    $graphics.DrawString($item.File, $labelFont, $aqua, 718, $y + 16)
    $graphics.DrawString($item.Note, $bodyFont, $muted, 718, $y + 50)
}

$bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)

$sampleBrush.Dispose()
$cardBrush.Dispose()
$cyanPen.Dispose()
$muted.Dispose()
$aqua.Dispose()
$cream.Dispose()
$smallFont.Dispose()
$bodyFont.Dispose()
$labelFont.Dispose()
$titleFont.Dispose()
$graphics.Dispose()
$bitmap.Dispose()

Write-Output $outputPath
