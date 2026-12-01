$ErrorActionPreference = 'Stop'
$dir = 'gaming-news-site'
$utf8 = New-Object System.Text.UTF8Encoding($false)

# Read data.json as raw text
$json = [IO.File]::ReadAllText("$dir/data.json", [Text.Encoding]::UTF8)

# Parse to check structure
$obj = $json | ConvertFrom-Json
Write-Output ("editions count: " + $obj.editions.Count)
Write-Output ("first edition date: " + $obj.editions[0].date)
Write-Output ("first edition keys: " + (($obj.editions[0].PSObject.Properties.Name) -join ','))

# Build new edition object
$sections = @(
    [PSCustomObject]@{
        name = 'Herní oznámení'
        items = @(
            [PSCustomObject]@{ star = $true;  text = 'Rockstar vydal druhý a dosud nejrozsáhlejší patch pro GTA 6, který opravuje pády hry, chyby v misích a odstraňuje i glitch s odemčenými snímky na Xboxu (Kotaku, Zing)' },
            [PSCustomObject]@{ star = $true;  text = 'Hráči prožívají poprvé odhalení Sheika v remaku The Legend of Zelda: Ocarina of Time na Switch 2 a jejich reakce se šíří internetem (IGN, Kotaku)' },
            [PSCustomObject]@{ star = $false; text = 'Star Wars: Starfighter s Ryanem Goslingem dostal první trailer plný rychlých vesmírných soubojů (Kotaku)' },
            [PSCustomObject]@{ star = $false; text = 'Subnautica 2 dostává první velkou aktualizaci s novým regionem, nebezpečným predátorem a podmořským strojem (Zing)' },
            [PSCustomObject]@{ star = $false; text = 'Gran Turismo 7 se příští týden dočká velké aktualizace s novými vozy a návratem kultovního okruhu (Zing)' },
            [PSCustomObject]@{ star = $false; text = 'Phantom Blade Zero, které má na Steamu 96 % pozitivních hodnocení, už má ve vývoji nový herní obsah (Kotaku)' },
            [PSCustomObject]@{ star = $false; text = 'Očekávané sci-fi RPG Exodus zveřejnilo hardwarové nároky (Zing)' },
            [PSCustomObject]@{ star = $false; text = 'Šéf RGG Studia vysvětluje netradiční ovládání soubojů ve hře Stranger Than Heaven (Zing)' },
            [PSCustomObject]@{ star = $false; text = 'Hráči GTA 6 vytvořili web katalogizující outfity a dokonce i dress-up hru s oblečením Lucie (IGN)' },
            [PSCustomObject]@{ star = $false; text = 'Supermassive Games (Until Dawn, The Quarry) podle pracovních inzerátů připravuje nový psychologický horor (Zing)' }
        )
        summary = 'Dění ovládlo GTA 6, které sbírá patche, komunitní projekty i spekulace o dalších hrách Rockstaru. Mezi dalšími tématy vyniká Zelda: Ocarina of Time remake a první trailer na Star Wars: Starfighter.'
    },
    [PSCustomObject]@{
        name = 'Business'
        items = @(
            [PSCustomObject]@{ star = $true;  text = 'GTA 6 tvořilo v prvním týdnu přes 40 % veškerého herního času na PS5 v USA a na Xboxu Series celosvětově (GamesIndustry.biz, Kotaku)' },
            [PSCustomObject]@{ star = $true;  text = 'Soundtrack GTA 6 je prvním herním albem, které dosáhlo 1. místa v žebříčku Billboard 200 (GamesIndustry.biz, Kotaku)' },
            [PSCustomObject]@{ star = $true;  text = 'Rockstar plánuje využít základ GTA 6 k mnohem rychlejšímu vývoji her a nové obsahy nebudou trvat deset let (IGN, Kotaku)' },
            [PSCustomObject]@{ star = $false; text = 'Německé studio Yager (Spec Ops: The Line), většinově vlastněné Tencentem, podalo předběžný návrh na insolvenci (GamesIndustry.biz)' },
            [PSCustomObject]@{ star = $false; text = 'Build a Rocket Boy, vývojář MindsEye, údajně žaluje youtubera o téměř 200 milionů dolarů, protože správci hledají způsob, jak splatit věřitele (GamesIndustry.biz)' },
            [PSCustomObject]@{ star = $false; text = 'Blizzard jmenoval Holly Longdale do čela nového týmu „Franchise Development & Strategic Ventures“, její místo u WoW přebírá Ion Hazzikostas (IGN)' },
            [PSCustomObject]@{ star = $false; text = 'Valve zrušilo únorový Steam Next Fest 2027 kvůli zahlcení novými hrami a nutnosti vylepšení (IGN, Kotaku)' },
            [PSCustomObject]@{ star = $false; text = 'Výnosy ze značky Zaklínač u CD Projekt Red vzrostly ve třetím čtvrtletí o 44 % (GamesIndustry.biz)' },
            [PSCustomObject]@{ star = $false; text = 'Britská herní značka GameCentral po 23 letech končí, Metro zavřelo její herní sekci (GamesIndustry.biz)' },
            [PSCustomObject]@{ star = $false; text = 'Best Buy opět začne prodávat filmy na 4K discích po úspěchu domácího vydání The Odyssey (IGN)' }
        )
        summary = 'Obchodní zprávy jsou rozdělené mezi rekordní úspěch GTA 6 a špatné zprávy pro menší hráče, například Yager a Build a Rocket Boy. Rockstar tak potvrzuje dominanci na trhu, zatímco část odvětví dál zápasí s krizí.'
    }
)

$newEdition = [PSCustomObject]@{
    date = '2026-12-01'
    title = 'Gaming News 2026-12-01'
    url = 'https://app.notion.com/p/Gaming-News-2026-12-01-429562df707b8165a62df56398b180d6'
    sections = $sections
}

# Remove duplicate date if present
$filtered = @($obj.editions | Where-Object { $_.date -ne '2026-12-01' })
Write-Output ("after dedup count: " + $filtered.Count)

$obj.editions = @($newEdition) + $filtered
$obj.generated = '2026-12-01'

# Serialize with 4-space indent, no BOM
$out = $obj | ConvertTo-Json -Depth 20
[IO.File]::WriteAllText("$dir/data.json", $out, $utf8)
Write-Output 'data.json updated'

# Rebuild index.html: replace JSON between 'const DATA = ' and ';' before newline 'const daysEl'
$html = [IO.File]::ReadAllText("$dir/index.html", [Text.Encoding]::UTF8)
$marker1 = 'const DATA = '
$marker2 = "`nconst daysEl"
$i1 = $html.IndexOf($marker1)
$i2 = $html.IndexOf($marker2)
if ($i1 -lt 0 -or $i2 -lt 0 -or $i2 -le $i1) { throw "markers not found: i1=$i1 i2=$i2" }
$segStart = $i1 + $marker1.Length
# find the ';' that terminates the DATA assignment, before marker2
$semi = $html.LastIndexOf(';', $i2)
if ($semi -lt $segStart) { throw 'semicolon not found' }
$newHtml = $html.Substring(0, $segStart) + $out.Trim() + $html.Substring($semi)
[IO.File]::WriteAllText("$dir/index.html", $newHtml, $utf8)
Write-Output 'index.html updated'
Write-Output ("new data.json bytes: " + ([IO.File]::ReadAllText("$dir/data.json", [Text.Encoding]::UTF8)).Length)
