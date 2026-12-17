$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$d = [IO.File]::ReadAllText('C:\Users\igors\Spark Workspace\gaming-news-site\data.json', $enc) | ConvertFrom-Json
if ($d.editions[0].date -ne '2026-12-14') { exit 1 }
if ($d.editions[0].sections[0].items[0].star -ne $true) { exit 1 }
if ($d.editions[0].sections[0].items[0].text.Contains('*')) { exit 1 }
if ($d.editions[0].sections[1].items.Count -lt 1) { exit 1 }
$dates = $d.editions | ForEach-Object { $_.date }
if (($dates | Group-Object | Where-Object { $_.Count -gt 1 }).Count -gt 0) { exit 1 }
Write-Output 'r1 OK: first=2026-12-14, star=true, no-dup, business non-empty'
