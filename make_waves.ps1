$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function Parse-Vcd ($path, $order) {
    $code2name = @{}; $cur = 0; $orderMap = @{}; $out = @()
    $order | ForEach-Object -Begin { $i = 0 } -Process { $orderMap[$_] = $i; $i++ }
    foreach ($line in Get-Content $path) {
        if ($line -match '^\$var\s+\w*\s*\d+\s+(\S+)\s+(\S+)') {
            $code = $Matches[1]; $name = $Matches[2]
            if ($orderMap.ContainsKey($name) -and -not $code2name.ContainsKey($code)) { $code2name[$code] = $name }
        } elseif ($line -match '^#(\d+)') { $cur = [int]$Matches[1] }
        elseif ($line -match '^b([01xz]+)\s+(\S+)$') {
            $c = $Matches[2]
            if ($code2name.ContainsKey($c)) { $out += [pscustomobject]@{ Sig=$code2name[$c]; T=$cur; V=$Matches[1] } }
        } elseif ($line -match '^([01xz])(.+)$') {
            $c = $Matches[2]
            if ($code2name.ContainsKey($c)) { $out += [pscustomobject]@{ Sig=$code2name[$c]; T=$cur; V=$Matches[1] } }
        }
    }
    return $out
}

function Get-Segments ($events, $sig, $tEnd) {
    $segs = @(); $curV = $null; $curT = 0
    foreach ($e in ($events | Where-Object { $_.Sig -eq $sig } | Sort-Object T)) {
        if ($null -eq $curV) { $curV = $e.V; $curT = $e.T }
        elseif ($e.V -ne $curV) { $segs += [pscustomobject]@{ T0=$curT; T1=$e.T; V=$curV }; $curV = $e.V; $curT = $e.T }
    }
    if ($null -ne $curV) { $segs += [pscustomobject]@{ T0=$curT; T1=$tEnd; V=$curV } }
    return $segs
}

function BinToHex ($bin, $width) {
    $b = $bin.PadLeft($width, '0')
    $hex = ''
    for ($i = $b.Length - 1; $i -ge 0; $i -= 4) {
        $start = [Math]::Max(0, $i - 3)
        $chunk = $b.Substring($start, $i - $start + 1)
        $d = 0
        foreach ($ch in $chunk.ToCharArray()) { if ($ch -eq '1') { $d = $d*2+1 } elseif ($ch -eq '0') { $d = $d*2 } else { $d = $d*2 } }
        $hex = ('{0:X}' -f $d) + $hex
    }
    return $hex
}

function Draw-Wave ($pngPath, $title, $events, $rows, $tEndPs) {
    $W = 1700; $rowH = 46; $top = 96; $left = 200; $right = 30
    $H = $top + $rows.Count * $rowH + 70
    $bmp = New-Object System.Drawing.Bitmap($W, $H)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.Clear([System.Drawing.Color]::FromArgb(2,6,23))
    $fTitle = New-Object System.Drawing.Font('Segoe UI', 17, [System.Drawing.FontStyle]::Bold)
    $fLab   = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
    $fSm    = New-Object System.Drawing.Font('Consolas', 10)
    $white  = [System.Drawing.Brushes]::White
    $cyan   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(56,189,248))
    $penGrid = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(30,41,59))
    $penCyan = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(56,189,248), 2)
    $penYel  = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(250,204,21), 2)
    $g.DrawString($title, $fTitle, $white, 20, 14)
    $g.DrawString('Time scale: 1 unit = 10,000 ps = 10 ns | Source: Icarus Verilog VCD - real RTL simulation, not hand-drawn', $fSm, $cyan, 20, 48)

    $x0 = $left; $x1 = $W - $right
    function X([double]$t) { $x0 + ($t / $tEndPs) * ($x1 - $x0) }

    for ($tt = 0; $tt -le $tEndPs; $tt += 20000) {
        $x = X $tt
        $g.DrawLine($penGrid, $x, $top - 8, $x, $H - 56)
        $g.DrawString(("{0:N0}" -f ($tt/1000)), $fSm, $cyan, $x - 14, $top - 30)
    }
    $g.DrawString('time (ns)', $fSm, $cyan, $x0, $H - 46)

    $rowIdx = 0
    foreach ($row in $rows) {
        $yTop = $top + $rowIdx * $rowH
        $yMid = $yTop + $rowH/2
        $g.DrawString($row.Name, $fLab, $white, 16, $yMid - 8)
        $g.DrawLine($penGrid, $x0, $yTop + $rowH - 2, $x1, $yTop + $rowH - 2)
        $segs = Get-Segments $events $row.SigName $tEndPs
        if ($row.Kind -eq 'bit') {
            $hiY = $yTop + 8; $loY = $yTop + $rowH - 12
            $pts = New-Object System.Collections.Generic.List[System.Drawing.PointF]
            foreach ($s in $segs) {
                $y = if ($s.V -eq '1') { $hiY } else { $loY }
                if ($pts.Count -eq 0) { $pts.Add([System.Drawing.PointF]::new((X $s.T0), $y)) }
                else {
                    $last = $pts[$pts.Count-1]
                    if ([math]::Abs($last.Y - $y) -gt 0.5) {
                        $pts.Add([System.Drawing.PointF]::new($last.X, $y))
                        $pts.Add([System.Drawing.PointF]::new((X $s.T0), $y))
                    }
                }
                $pts.Add([System.Drawing.PointF]::new((X $s.T1), $y))
            }
            if ($pts.Count -gt 1) { $g.DrawLines($penCyan, $pts.ToArray()) }
        } else {
            $bTop = $yTop + 6; $bBot = $yTop + $rowH - 10
            foreach ($s in $segs) {
                $rx0 = X $s.T0; $rx1 = X $s.T1
                if ($rx1 - $rx0 -lt 2) { continue }
                $g.DrawRectangle($penYel, $rx0, $bTop, $rx1 - $rx0, $bBot - $bTop)
                $label = $s.V
                if ($row.Fmt -eq 'hex') { $label = BinToHex $s.V $row.Width }
                elseif ($row.Fmt -eq 'bin') { $label = $s.V.PadLeft($row.Width, '0') }
                if (($rx1 - $rx0) -gt 36) { $g.DrawString($label, $fSm, $white, $rx0 + 4, $bTop + 4) }
            }
        }
        $rowIdx++
    }
    $bmp.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    Write-Host "Wrote $pngPath"
}

$sim = 'C:\Users\eskal\Downloads\minor project 2\sim'
$out = 'C:\Users\eskal\Downloads\minor project 2'

$events = Parse-Vcd "$sim\alu_tb.vcd" @('a','b','opcode','result','zero','carry','overflow')
$rows = @(
    @{ Name='a[7:0]';       SigName='a';        Kind='bus'; Fmt='hex'; Width=8 },
    @{ Name='b[7:0]';       SigName='b';        Kind='bus'; Fmt='hex'; Width=8 },
    @{ Name='opcode[2:0]';  SigName='opcode';   Kind='bus'; Fmt='bin'; Width=3 },
    @{ Name='result[7:0]';  SigName='result';   Kind='bus'; Fmt='hex'; Width=8 },
    @{ Name='zero';         SigName='zero';     Kind='bit'; Fmt='' },
    @{ Name='carry';        SigName='carry';    Kind='bit'; Fmt='' },
    @{ Name='overflow';     SigName='overflow'; Kind='bit'; Fmt='' }
)
Draw-Wave "$out\wave_alu_clean.png" 'ALU Waveform - All Operations (Icarus Verilog VCD)' $events $rows 220000
Write-Host 'Done - wave_alu_clean.png'
