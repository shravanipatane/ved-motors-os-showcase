param(
    [string]$Root = 'C:\Projects\ved-motors-os-showcase\video',
    [string]$Font = 'C:\Windows\Fonts\segoeuib.ttf'
)
$ErrorActionPreference = 'Stop'

# Clip name, label, start second in the SHORT video (-1 = not in short)
$clips = @(
    @('O01-login-dashboard',   'Owner  |  Dashboard',             3),
    @('O02-add-customer',      'Owner  |  Customers',             0),
    @('O03-edit-customer',     'Owner  |  Customer profile',     -1),
    @('O04-booking',           'Owner  |  New booking',           0),
    @('O05-inventory',         'Owner  |  Inventory',            -1),
    @('O06-quotation',         'Owner  |  Quotation',             0),
    @('O07-delivery',          'Owner  |  Delivery',             -1),
    @('O08-employees',         'Owner  |  Employees',            -1),
    @('O09-reports',           'Owner  |  Reports',               0),
    @('O10-csv',               'Owner  |  CSV export',            0),
    @('O11-other',             'Owner  |  More sections',        -1),
    @('E01-login-dashboard',   'Employee  |  Dashboard',          3),
    @('E02-customer-booking',  'Employee  |  Customer booking',  -1),
    @('E03-other',             'Employee  |  Other sections',    -1),
    @('E04-restriction',       'Employee  |  Access restriction',-1)
)
$shortSeconds = 9

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw 'FFmpeg not found. Open a NEW PowerShell window.' }
if (-not (Test-Path $Font)) { throw "Font not found: $Font" }
$raw = Join-Path $Root 'raw'
$final = Join-Path $Root 'final'
$build = Join-Path $Root ('build\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force -Path $final, $build | Out-Null
$fullOut  = Join-Path $final 'ved-motors-os-full-demo.mp4'
$shortOut = Join-Path $final 'ved-motors-os-linkedin-launch.mp4'
foreach ($f in $fullOut, $shortOut) {
    if (Test-Path $f) { throw "Already exists, so nothing was changed. Rename or move it first: $f" }
}
Copy-Item $Font (Join-Path $build 'font.ttf')
$music = Join-Path $Root 'music.mp3'
$enc = @('-r','30','-c:v','libx264','-preset','medium','-crf','18','-pix_fmt','yuv420p',
         '-c:a','aac','-ar','48000','-ac','2','-video_track_timescale','30000')
$silence = @('-f','lavfi','-i','anullsrc=r=48000:cl=stereo')

function Run-FFmpeg($a) {
    & ffmpeg -hide_banner -loglevel error -n @a
    if ($LASTEXITCODE -ne 0) { throw 'FFmpeg failed. Read the message above.' }
}
function Draw($name, $text, $size, $color, $y) {
    Set-Content -Path "$name.txt" -Value $text -Encoding ascii -NoNewline
    "drawtext=fontfile=font.ttf:textfile=$name.txt:expansion=none:fontsize=${size}:fontcolor=${color}:x=(w-text_w)/2:y=$y"
}
function New-Card($out, $seconds, $title, $line1, $line2) {
    $vf = @( (Draw "$out-a" $title 110 'white' 340) )
    if ($line1) { $vf += Draw "$out-b" $line1 46 '0xdbe4f0' 540 }
    if ($line2) { $vf += Draw "$out-c" $line2 34 '0xf59e0b' 640 }
    $vf += "fade=t=in:d=0.4,fade=t=out:st=$($seconds - 0.4):d=0.4"
    Run-FFmpeg (@('-f','lavfi','-i','color=c=0x0f1b2d:s=1920x1080:r=30') + $silence +
        @('-vf', ($vf -join ','), '-t', $seconds) + $enc + @("$out.mp4"))
}
function New-Segment($source, $out, $label, $start, $length) {
    $vf = 'fps=30,scale=1920:1000:force_original_aspect_ratio=decrease,' +
          'pad=1920:1080:(ow-iw)/2:80+(1000-ih)/2:color=0x0f1b2d,setsar=1,' +
          (Draw $out $label 36 'white' 18)
    $a = @()
    if ($start -gt 0) { $a += @('-ss', $start) }
    $a += @('-i', $source) + $silence + @('-map','0:v:0','-map','1:a:0','-vf', $vf)
    if ($length -gt 0) { $a += @('-t', $length) }
    Run-FFmpeg ($a + @('-shortest') + $enc + @("$out.mp4"))
}
function Join-Video($parts, $out) {
    $list = 'list-' + [IO.Path]::GetFileNameWithoutExtension($out) + '.txt'
    Set-Content -Path $list -Value ($parts | ForEach-Object { "file '$_.mp4'" }) -Encoding ascii
    if (Test-Path $music) {
        Run-FFmpeg (@('-f','concat','-safe','0','-i',$list,'-stream_loop','-1','-i',$music,
            '-map','0:v','-map','1:a','-c:v','copy','-af','volume=0.15','-c:a','aac','-ar','48000',
            '-shortest','-movflags','+faststart',$out))
    } else {
        Run-FFmpeg @('-f','concat','-safe','0','-i',$list,'-c','copy','-movflags','+faststart',$out)
    }
}

Push-Location $build
try {
    New-Card 'intro' 4 'VED MOTORS OS' 'A Business Management System for Automobile Showrooms' 'Designed to streamline showroom operations through connected business workflows.'
    New-Card 'end' 4 'VED MOTORS OS' 'github.com/shravanipatane/ved-motors-os-showcase' ''
    $full = @('intro'); $short = @('intro'); $missing = @(); $role = ''
    foreach ($c in $clips) {
        $name, $label, $at = $c
        $src = Get-ChildItem -Path $raw -File |
            Where-Object { $_.BaseName -eq $name -and $_.Extension -match '^\.(mkv|mp4|mov)$' } |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if (-not $src) { $missing += $name; continue }
        Write-Host "Processing $($src.Name)"
        $r = if ($name.StartsWith('O')) { 'Owner' } else { 'Employee' }
        if ($r -ne $role) {
            New-Card "card-$r" 3 "$r Experience" '' ''
            $full += "card-$r"; $role = $r
        }
        New-Segment $src.FullName "full-$name" $label 0 0
        $full += "full-$name"
        if ($at -ge 0) {
            New-Segment $src.FullName "short-$name" $label $at $shortSeconds
            $short += "short-$name"
        }
    }
    if ($full.Count -eq 1) { throw "No recordings found in $raw" }
    Join-Video ($full + 'end') $fullOut
    Join-Video ($short + 'end') $shortOut
}
finally { Pop-Location }

Write-Host "Done: $fullOut and $shortOut"
if ($missing) { Write-Warning ('Not included (no recording): ' + ($missing -join ', ')) }
