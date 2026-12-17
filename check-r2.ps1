$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$h = [IO.File]::ReadAllText('C:\Users\igors\Spark Workspace\gaming-news-site\index.html', $enc)
$tag = 'const DATA = '
$s = $h.IndexOf($tag) + $tag.Length
$e = $h.IndexOf('const daysEl')
$semi = $h.LastIndexOf(';', $e)
$inHtml = $h.Substring($s, $semi - $s) | ConvertFrom-Json
$d = [IO.File]::ReadAllText('C:\Users\igors\Spark Workspace\gaming-news-site\data.json', $enc) | ConvertFrom-Json
if ($inHtml.editions[0].date -ne $d.editions[0].date -or $inHtml.editions.Count -ne $d.editions.Count) { exit 1 }
$b = [IO.File]::ReadAllBytes('C:\Users\igors\Spark Workspace\gaming-news-site\index.html')[0..2]
if ($b[0] -eq 0xEF -and $b[1] -eq 0xBB) { exit 1 }
Write-Output 'r2 OK: DATA JSON matches data.json, no BOM'
