Add-Type -AssemblyName System.Drawing

$destDirs = @(
    "assets/tilemap-level 2/sliced",
    "assets/tilemap level 2/sliced"
)
foreach ($d in $destDirs) {
    if (!(Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

function Slice-Clean {
    param(
        [string]$sheetPath,
        [int]$x, [int]$y, [int]$w, [int]$h,
        [string]$name,
        [switch]$keepSolid
    )
    $src = [System.Drawing.Bitmap]::FromFile($sheetPath)
    if ($x + $w -gt $src.Width) { $w = $src.Width - $x }
    if ($y + $h -gt $src.Height) { $h = $src.Height - $y }

    $rect = [System.Drawing.Rectangle]::new($x, $y, $w, $h)
    $bmp = $src.Clone($rect, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $src.Dispose()

    if (-not $keepSolid) {
        $trans = [System.Drawing.Color]::FromArgb(0, 0, 0, 0)
        for ($px = 0; $px -lt $bmp.Width; $px++) {
            for ($py = 0; $py -lt $bmp.Height; $py++) {
                $c = $bmp.GetPixel($px, $py)
                # Check neutral grey background (compression artifacts tolerance)
                $isGrey = ($c.R -ge 118 -and $c.R -le 158 -and 
                           $c.G -ge 118 -and $c.G -le 158 -and 
                           $c.B -ge 118 -and $c.B -le 158 -and 
                           [Math]::Abs($c.R - $c.G) -le 14 -and 
                           [Math]::Abs($c.G - $c.B) -le 14 -and 
                           [Math]::Abs($c.R - $c.B) -le 14)
                # White or near-white or light grey text letters
                $isWhiteText = ($c.R -ge 185 -and $c.G -ge 185 -and $c.B -ge 185 -and 
                                [Math]::Abs($c.R - $c.G) -le 10 -and [Math]::Abs($c.G - $c.B) -le 10)
                if ($isGrey -or $isWhiteText) {
                    $bmp.SetPixel($px, $py, $trans)
                }
            }
        }
    }

    foreach ($d in $destDirs) {
        $out = Join-Path $d "$name.png"
        $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    $bmp.Dispose()
    Write-Output "Cleaned & Sliced: $name ($w x $h)"
}

Write-Output "=== 1. TERRAIN ==="
$t = "assets/tilemap level 2/Terrain.jpeg"
# Grass tiles (row 1 & 2)
Slice-Clean $t 15 48 155 86 "grass_01"
Slice-Clean $t 188 48 155 86 "grass_02"
Slice-Clean $t 362 48 155 86 "grass_03"
Slice-Clean $t 535 48 155 86 "grass_04"
Slice-Clean $t 708 48 155 86 "grass_05"
Slice-Clean $t 15 145 155 86 "grass_06"
Slice-Clean $t 188 145 155 86 "grass_07"
Slice-Clean $t 362 145 155 86 "grass_08"
Slice-Clean $t 535 145 155 86 "grass_09"

# Sandy dirt path tiles (True coordinates Y=225, H=70)
Slice-Clean $t 15 225 155 70 "dirt_01"
Slice-Clean $t 188 225 155 70 "dirt_02"
Slice-Clean $t 362 225 155 70 "dirt_03"
Slice-Clean $t 535 225 155 70 "dirt_04"
Slice-Clean $t 708 225 155 70 "dirt_05"

# Transitions
Slice-Clean $t 15 360 170 85 "trans_straight_01"
Slice-Clean $t 210 360 220 85 "trans_concave_01"
Slice-Clean $t 460 360 230 85 "trans_convex_01"

Write-Output "=== 2. BANGUNAN ==="
$b = "assets/tilemap level 2/Bangunan.jpeg"
Slice-Clean $b 16 48 195 80 "wall_straight"
Slice-Clean $b 230 48 210 80 "wall_archway"
Slice-Clean $b 470 48 185 80 "wall_slit"
Slice-Clean $b 690 48 110 85 "wall_corner_in"
Slice-Clean $b 805 48 110 85 "wall_corner_out"
Slice-Clean $b 940 48 135 85 "wall_outer"
Slice-Clean $b 16 210 195 70 "wall_straight_02"
Slice-Clean $b 230 210 200 70 "wall_reinforced"
Slice-Clean $b 470 210 190 70 "wall_t_junction"
Slice-Clean $b 705 210 195 58 "wall_ruined"
Slice-Clean $b 235 390 320 220 "gatehouse"
Slice-Clean $b 990 410 280 270 "hut"
Slice-Clean $b 20 645 220 85 "rubble_01"
Slice-Clean $b 270 645 220 85 "rubble_02"
Slice-Clean $b 520 645 160 85 "rubble_03"
Slice-Clean $b 720 645 180 85 "rubble_04"

Write-Output "=== 3. FOLIASI-POHON ==="
$f = "assets/tilemap level 2/Foliasi-Pohon.jpeg"
Slice-Clean $f 15 15 280 290 "tree_big_01"
Slice-Clean $f 310 15 280 290 "tree_big_02"
Slice-Clean $f 615 130 135 180 "tree_med_01"
Slice-Clean $f 760 150 115 160 "tree_med_02"
Slice-Clean $f 885 185 105 105 "tree_small_01"
Slice-Clean $f 1010 245 65 50 "tree_sapling_01"
Slice-Clean $f 1100 245 65 50 "tree_sapling_02"
Slice-Clean $f 15 460 185 130 "bush_01"
Slice-Clean $f 225 460 175 130 "bush_02"
Slice-Clean $f 415 505 140 85 "bush_03"
Slice-Clean $f 580 480 145 110 "bush_04"
Slice-Clean $f 750 490 150 100 "bush_05"
Slice-Clean $f 930 515 120 75 "bush_06"
Slice-Clean $f 1070 515 125 75 "bush_07"
Slice-Clean $f 1225 530 100 60 "bush_08"
Slice-Clean $f 15 690 245 60 "log_01"
Slice-Clean $f 315 690 130 60 "log_02"
Slice-Clean $f 450 690 235 60 "log_03"
Slice-Clean $f 665 690 205 60 "log_04"
Slice-Clean $f 860 690 215 60 "log_05"

Write-Output "=== 4. PROPS-KECIL ==="
$p = "assets/tilemap level 2/Props-Kecil.jpeg"
Slice-Clean $p 25 125 65 55 "rock_01"
Slice-Clean $p 115 110 85 70 "rock_02"
Slice-Clean $p 225 115 75 65 "rock_03"
Slice-Clean $p 335 125 70 55 "rock_04"
Slice-Clean $p 435 95 135 85 "rock_05"
Slice-Clean $p 600 95 130 85 "rock_06"
Slice-Clean $p 350 310 80 70 "rock_10"
Slice-Clean $p 460 270 140 110 "rock_11"
Slice-Clean $p 785 95 105 100 "crate_01"
Slice-Clean $p 925 95 105 100 "crate_02"
Slice-Clean $p 45 480 60 135 "torch_ground_01"
Slice-Clean $p 180 500 130 100 "campfire_02"

Write-Output "=== RESLICING COMPLETE ==="
