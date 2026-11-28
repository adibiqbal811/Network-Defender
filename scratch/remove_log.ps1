Add-Type -AssemblyName System.Drawing

$mapPath = "assets/tilemap-level 2/map-jadi-level-2.jpeg"
$map = [System.Drawing.Bitmap]::FromFile($mapPath)
$w = $map.Width
$h = $map.Height

# Bounding box of the log: x from 920 to 1070, y from 180 to 260
$minX = 925
$maxX = 1070
$minY = 180
$maxY = 260

$boxW = $maxX - $minX + 1
$boxH = $maxY - $minY + 1

$isMask = New-Object "bool[,]" $boxW, $boxH

for ($bx = 0; $bx -lt $boxW; $bx++) {
    for ($by = 0; $by -lt $boxH; $by++) {
        $gx = $minX + $bx
        $gy = $minY + $by
        $c = $map.GetPixel($gx, $gy)
        # Condition for grass: green is strong and dominant
        $isGrass = ($c.G -gt ($c.R + 20) -and $c.G -gt ($c.B + 50) -and $c.G -ge 115 -and $c.R -lt 165)
        # We only mask the log itself (not the rock on the right or the path below)
        if (-not $isGrass -and $bx -ge 5 -and $bx -le ($boxW - 10) -and $by -ge 5 -and $by -le ($boxH - 8)) {
            $isMask[$bx, $by] = $true
        }
    }
}

# Dilate mask by 3 pixels to swallow the entire outline and anti-aliasing
$dilated = New-Object "bool[,]" $boxW, $boxH
for ($bx = 0; $bx -lt $boxW; $bx++) {
    for ($by = 0; $by -lt $boxH; $by++) {
        $found = $false
        for ($dx = -3; $dx -le 3; $dx++) {
            for ($dy = -3; $dy -le 3; $dy++) {
                $nx = $bx + $dx
                $ny = $by + $dy
                if ($nx -ge 0 -and $nx -lt $boxW -and $ny -ge 0 -and $ny -lt $boxH) {
                    if ($isMask[$nx, $ny]) { $found = $true; break }
                }
            }
            if ($found) { break }
        }
        $dilated[$bx, $by] = $found
    }
}

# Grid for harmonic interpolation
$rGrid = New-Object "double[,]" $boxW, $boxH
$gGrid = New-Object "double[,]" $boxW, $boxH
$bGrid = New-Object "double[,]" $boxW, $boxH

for ($bx = 0; $bx -lt $boxW; $bx++) {
    for ($by = 0; $by -lt $boxH; $by++) {
        $c = $map.GetPixel($minX + $bx, $minY + $by)
        $rGrid[$bx, $by] = [double]$c.R
        $gGrid[$bx, $by] = [double]$c.G
        $bGrid[$bx, $by] = [double]$c.B
    }
}

# 300 iterations of Laplace relaxation for smooth seamless gradient
for ($iter = 0; $iter -lt 300; $iter++) {
    for ($bx = 1; $bx -lt ($boxW - 1); $bx++) {
        for ($by = 1; $by -lt ($boxH - 1); $by++) {
            if ($dilated[$bx, $by]) {
                $rGrid[$bx, $by] = ($rGrid[$bx-1, $by] + $rGrid[$bx+1, $by] + $rGrid[$bx, $by-1] + $rGrid[$bx, $by+1]) * 0.25
                $gGrid[$bx, $by] = ($gGrid[$bx-1, $by] + $gGrid[$bx+1, $by] + $gGrid[$bx, $by-1] + $gGrid[$bx, $by+1]) * 0.25
                $bGrid[$bx, $by] = ($bGrid[$bx-1, $by] + $bGrid[$bx+1, $by] + $bGrid[$bx, $by-1] + $bGrid[$bx, $by+1]) * 0.25
            }
        }
    }
}

# Apply result onto map
for ($bx = 0; $bx -lt $boxW; $bx++) {
    for ($by = 0; $by -lt $boxH; $by++) {
        $isDil = $dilated[$bx, $by]
        if ($isDil) {
            $rVal = $rGrid[$bx, $by]
            $gVal = $gGrid[$bx, $by]
            $bVal = $bGrid[$bx, $by]
            $rv = [int][Math]::Round($rVal)
            $gv = [int][Math]::Round($gVal)
            $bv = [int][Math]::Round($bVal)
            if ($rv -lt 0) { $rv = 0 } elseif ($rv -gt 255) { $rv = 255 }
            if ($gv -lt 0) { $gv = 0 } elseif ($gv -gt 255) { $gv = 255 }
            if ($bv -lt 0) { $bv = 0 } elseif ($bv -gt 255) { $bv = 255 }
            $map.SetPixel($minX + $bx, $minY + $by, [System.Drawing.Color]::FromArgb(255, $rv, $gv, $bv))
        }
    }
}

# Save updated map to both locations
$map.Save("assets/tilemap-level 2/map-jadi-level-2.jpeg", [System.Drawing.Imaging.ImageFormat]::Jpeg)
$map.Save("assets/tilemap level 2/map-jadi-level-2.jpeg", [System.Drawing.Imaging.ImageFormat]::Jpeg)

# Also save a crop of the edited area to verify
$rectVerify = [System.Drawing.Rectangle]::new(880, 160, 220, 130)
$cropVerify = $map.Clone($rectVerify, $map.PixelFormat)
$cropVerify.Save("C:/Users/USER/.gemini/antigravity/brain/00da6152-8181-4856-aef6-b693376ff675/crop_log_after.png", [System.Drawing.Imaging.ImageFormat]::Png)
$cropVerify.Dispose()

$map.Dispose()
Write-Output "Successfully removed fallen log from map-jadi-level-2.jpeg"
