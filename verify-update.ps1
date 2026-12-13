$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '.'
$dataPath = Join-Path $root 'data.json'
$htmlPath = Join-Path $root 'index.html'

$data = [Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes($dataPath)) | ConvertFrom-Json
$dates = @($data.editions | ForEach-Object { $_.date })

# r2: newest three editions in order, no duplicates, 2026-12-10 still present
if (($dates[0..2] -join ',') -ne '2026-12-13,2026-12-12,2026-12-11') { Write-Output 'FAIL: order'; exit 1 }
$dup = $dates | Group-Object | Where-Object { $_.Count -gt 1 }
if ($dup) { Write-Output ('FAIL: duplicates ' + ($dup.Name -join ',')); exit 1 }
if (@($dates | Where-Object { $_ -eq '2026-12-10' }).Count -ne 1) { Write-Output 'FAIL: 2026-12-10 missing'; exit 1 }
foreach ($d in @('2026-12-13','2026-12-12','2026-12-11')) {
    $e = $data.editions | Where-Object { $_.date -eq $d } | Select-Object -First 1
    if ($e.title -ne ('Gaming News ' + $d)) { Write-Output ('FAIL: title ' + $d); exit 1 }
    if (-not $e.url) { Write-Output ('FAIL: url ' + $d); exit 1 }
    if ($e.sections.Count -lt 2) { Write-Output ('FAIL: sections ' + $d); exit 1 }
    if (-not $e.sections[0].summary) { Write-Output ('FAIL: summary ' + $d); exit 1 }
}

# r3: index.html DATA equals data.json, structure preserved
$h = [Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes($htmlPath))
$j = ([Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes($dataPath))).Trim()
if (-not $h.Contains('const DATA = ' + $j + ';')) { Write-Output 'FAIL: DATA mismatch'; exit 1 }
if (-not $h.Contains('const daysEl')) { Write-Output 'FAIL: daysEl missing'; exit 1 }

# r6: old editions kept
if ($data.editions.Count -lt 10) { Write-Output 'FAIL: too few editions'; exit 1 }

# r5: committed and pushed
$head = git -C $root rev-parse HEAD
$origin = git -C $root rev-parse origin/main
$msg = git -C $root log -1 --pretty=%s
if ($msg -ne 'Daily update 2026-12-13') { Write-Output ('FAIL: commit message ' + $msg); exit 1 }
if ($head -ne $origin) { Write-Output 'FAIL: not pushed'; exit 1 }

Write-Output ('OK: ' + $dates.Count + ' editions, newest ' + $dates[0] + ', DATA match, pushed ' + $head.Substring(0,7))
exit 0
