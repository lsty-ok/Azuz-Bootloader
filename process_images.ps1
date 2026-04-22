Add-Type -AssemblyName System.Drawing

try {
    # 1. Background Resize & Crop
    $imgPath = 'c:\DevProjects\Azuz_Boot\Asst\1920 x 1200 Kaurokowaguri.jpeg'
    $bmp = [System.Drawing.Bitmap]::FromFile($imgPath)

    # Versi 1920x1200
    $bmp1200 = New-Object System.Drawing.Bitmap(1920, 1200)
    $g = [System.Drawing.Graphics]::FromImage($bmp1200)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($bmp, 0, 0, 1920, 1200)
    $bmp1200.Save('c:\DevProjects\Azuz_Boot\backgrounds\1920x1200.png', [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()

    # Versi 1920x1080 (crop 60px atas dan bawah)
    $bmp1080 = New-Object System.Drawing.Bitmap(1920, 1080)
    $g2 = [System.Drawing.Graphics]::FromImage($bmp1080)
    $g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $srcRect = New-Object System.Drawing.Rectangle(0, 60, 1920, 1080)
    $destRect = New-Object System.Drawing.Rectangle(0, 0, 1920, 1080)
    $g2.DrawImage($bmp1200, $destRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
    $bmp1080.Save('c:\DevProjects\Azuz_Boot\backgrounds\1920x1080.png', [System.Drawing.Imaging.ImageFormat]::Png)
    $g2.Dispose()

    $bmp.Dispose()
    $bmp1200.Dispose()
    $bmp1080.Dispose()

    # 2. Bikin gambar particle.png (bola cahaya biru halus)
    $pSize = 32
    $bmpP = New-Object System.Drawing.Bitmap($pSize, $pSize)
    $center = $pSize / 2
    for ($y = 0; $y -lt $pSize; $y++) {
        for ($x = 0; $x -lt $pSize; $x++) {
            $dx = $x - $center + 0.5
            $dy = $y - $center + 0.5
            $dist = [Math]::Sqrt($dx*$dx + $dy*$dy)
            if ($dist -lt $center) {
                $alphaRatio = 1 - [Math]::Pow(($dist / $center), 1.2)
                $alpha = [int](255 * $alphaRatio)
                if ($alpha -lt 0) { $alpha = 0 }
                if ($alpha -gt 255) { $alpha = 255 }
                $color = [System.Drawing.Color]::FromArgb($alpha, 130, 170, 255) # Soft Blue / Cyan
                $bmpP.SetPixel($x, $y, $color)
            }
        }
    }
    $bmpP.Save('c:\DevProjects\Azuz_Boot\plymouth\azuz-plymouth\particle.png', [System.Drawing.Imaging.ImageFormat]::Png)
    $bmpP.Dispose()
    
    Write-Host "✅ Aset gambar berhasil dikonversi menggunakan .NET System.Drawing!" -ForegroundColor Green
} catch {
    Write-Error $_.Exception.Message
}
