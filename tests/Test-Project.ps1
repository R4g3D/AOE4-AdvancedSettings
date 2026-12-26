#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$assets = Join-Path $root 'assets'
$descriptor = Join-Path $root 'Advanced Settings.aoe4mod'
$required = @(
    'LICENSE.md', 'README.md', 'CHANGELOG.md', 'CONTRIBUTING.md',
    'docs/BUILDING.md', 'docs/PUBLISHING.md', 'docs/MOD_DESCRIPTION.md', 'docs/COMPATIBILITY.md',
    'docs/RELEASING.md', 'docs/TROUBLESHOOTING.md', 'docs/CIVILISATIONS.md',
    '.github/ISSUE_TEMPLATE/bug.yml', '.github/ISSUE_TEMPLATE/feature.yml',
    '.github/pull_request_template.md', '.github/workflows/validate.yml', '.github/workflows/prepare-release.yml',
    'scripts/Build-Mod.ps1', 'scripts/release-version.js'
)
foreach ($relative in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $relative) -PathType Leaf)) {
        throw "Missing required source release input $relative."
    }
}
[xml]$project = Get-Content -LiteralPath $descriptor -Raw
$projectId = [guid]$project.Mod.ID
$guidText = $projectId.ToString('N')
$bytes = $projectId.ToByteArray()
if ($projectId -eq [guid]::Empty -or $guidText -in @('64c5019a145c4e4da448dbd3adeea61e', '44cb5da6a51e4a2da2a870b16c7e4927') -or
    $project.Mod.Type -ne 'Extension' -or $project.Mod.DataGenericPath -ne 'assets' -or
    $project.Mod.LocDBPath -ne 'locdb\Advanced Settings.locdb') {
    throw 'The project identity or Game Mode extension configuration is invalid.'
}
[xml]$burn = Get-Content -LiteralPath (Join-Path $assets '_default.burnproj') -Raw
if ($burn.SelectSingleNode('//*[local-name()="NiceName"]').InnerText -ne $guidText) {
    throw 'The archive GUID does not match the project GUID.'
}
if ($burn.SelectSingleNode('//*[local-name()="NiceName"]/../*[local-name()="Name"]').InnerText -ne 'Advanced_Settings' -or
    -not $burn.SelectSingleNode('//*[local-name()="BurnRule"][*[local-name()="Alias"]="info" and *[local-name()="Burner"]="RRTextureBurner" and *[local-name()="Includes"]="mod.*"]')) {
    throw 'The package name or thumbnail burn rule is missing.'
}
$cover = [IO.File]::ReadAllBytes((Join-Path $assets 'mod.png'))
if ($cover.Length -lt 24 -or (($cover[0..7]) -join ',') -ne '137,80,78,71,13,10,26,10' -or
    (($cover[16..23]) -join ',') -ne '0,0,7,128,0,0,4,56') {
    throw 'The mod cover must be a 1920x1080 PNG matching the stock Editor template.'
}

$locFile = Get-Item -LiteralPath (Join-Path $assets $project.Mod.LocDBPath)
[xml]$locDatabase = Get-Content -LiteralPath $locFile.FullName -Raw
$locales = @($locDatabase.SelectNodes('//*[local-name()="Locale"]/*[local-name()="Name"]') |
    ForEach-Object { $_.InnerText.ToLowerInvariant() })
$localeIds = @{}
foreach ($locale in $locales) {
    $csv = Join-Path $locFile.DirectoryName "$($locFile.BaseName)_$locale.csv"
    $localeIds[$locale] = @{}
    foreach ($row in Import-Csv -LiteralPath $csv -Encoding UTF8) {
        if ($localeIds[$locale].ContainsKey($row.ID)) {
            throw "Duplicate localisation key $($row.ID) in $csv."
        }
        $localeIds[$locale][$row.ID] = $true
        if ($row.ID -eq '1' -and $row.Text -ne 'Advanced Settings' -and $row.TranslatedText -ne 'Advanced Settings') {
            throw "Wrong public title in $csv."
        }
    }
    foreach ($id in 397..413) {
        if (-not $localeIds[$locale].ContainsKey([string]$id)) {
            throw "Missing new localisation key $id in $csv."
        }
    }
}

$scars = @(Get-ChildItem -LiteralPath (Join-Path $assets 'scar') -Filter '*.scar' -Recurse)
foreach ($scar in $scars) {
    $data = [IO.File]::ReadAllText($scar.FullName)
    foreach ($match in [regex]::Matches($data, '\$([0-9a-f]{32}):(\d+)')) {
        if ($match.Groups[1].Value -ne $guidText -or -not $localeIds.en.ContainsKey($match.Groups[2].Value)) {
            throw "Unresolved mod string $($match.Value) in $($scar.Name)."
        }
    }
}

$prefix = 'option_game_setting_'
$options = @{
    starting_resources_multiplier = @(1, 2, 3, 5, 10, 20)
    resource_gathering_multiplier = @(1, 2, 3, 5, 10, 20)
    resource_deposit_multiplier = @(1, 2, 3, 5, 10, 20, 50, 100)
}
$modes = @(Get-ChildItem -LiteralPath (Join-Path $assets 'scar\winconditions') -Filter '*.rdo')
$rdos = @(Get-Item -LiteralPath (Join-Path $assets 'mod.rdo')) + $modes
$modeNames = @{}
$modParts = @(0..3 | ForEach-Object { [BitConverter]::ToUInt32($bytes, 4 * $_) })
foreach ($file in $rdos) {
    [xml]$data = Get-Content -LiteralPath $file.FullName -Raw
    $objectIds = @{}
    foreach ($node in $data.SelectNodes('//DataObject')) {
        if ($objectIds.ContainsKey($node.Id)) {
            throw "Duplicate reflected object $($node.Id) in $($file.Name)."
        }
        $objectIds[$node.Id] = $node
    }
    foreach ($ref in $data.SelectNodes('//DataValue[@Name]')) {
        if (-not $objectIds.ContainsKey($ref.InnerText) -or $objectIds[$ref.InnerText].OwnerId -ne $ref.ParentNode.ParentNode.Id) {
            throw "Unresolved reflected object $($ref.InnerText) in $($file.Name)."
        }
    }
    foreach ($loc in $data.SelectNodes('//DataObject[@Type="util::ReflectLocString"]')) {
        $owner = @(
            foreach ($part in 0..3) {
                [uint32]$loc.SelectSingleNode("DataProperty[@Name='m_modPart$part']").Value
            }
        )
        if (($owner -join ',') -eq ($modParts -join ',')) {
            $key = $loc.SelectSingleNode('DataProperty[@Name="m_locStringKey"]').Value
            if (-not $localeIds.en.ContainsKey($key)) {
                throw "Missing English localisation key $key in $($file.Name)."
            }
        } elseif (($owner -join ',') -ne '0,0,0,0') {
            throw "Foreign localisation GUID in $($file.Name)."
        }
    }
    if ($file.Name -eq 'mod.rdo') {
        $metadata = $data.SelectSingleNode('/DataWarehouse/DataObject[@Type="Mod"]')
        if (-not $metadata -or $metadata.Name -ne 'Advanced Settings' -or
            -not $metadata.SelectSingleNode('DataProperty[@Name="m_name"]//DataProperty[@Name="m_locStringKey" and @Value="1"]') -or
            -not $metadata.SelectSingleNode('DataProperty[@Name="m_description"]//DataProperty[@Name="m_locStringKey" and @Value="2"]')) {
            throw 'The Mod Browser must use localisation keys 1 and 2.'
        }
        continue
    }

    $winCondition = $data.SelectSingleNode('/DataWarehouse/DataObject[@Type="WinCondition"]')
    $modeName = $winCondition.SelectSingleNode('DataProperty[@Name="m_name"]').Value
    if ($modeName -notmatch '^r4g3d_advanced_settings_[a-z_]+$' -or $modeNames.ContainsKey($modeName) -or
        $winCondition.SelectSingleNode('DataProperty[@Name="m_observerModeOnly" and @Value="true"]') -or
        $winCondition.SelectSingleNode('DataProperty[@Name="m_scarObserverFile" and @Value!=""]')) {
        throw "Unexpected Game Mode identity or Observer configuration in $($file.Name)."
    }
    $modeNames[$modeName] = $true
    $entry = $data.SelectSingleNode('//DataProperty[@Name="m_scarWinConditionFile"]').Value
    if (-not (Test-Path -LiteralPath (Join-Path $assets "scar\$entry.scar") -PathType Leaf)) {
        throw "Missing game-mode script $entry."
    }
    $keys = @($data.SelectNodes('//DataProperty[@Name="m_key"]'))
    foreach ($optionName in $options.Keys) {
        $matching = @($keys | Where-Object Value -eq "$prefix$optionName")
        if ($file.BaseName -eq 'ags_tournament_nomad') {
            if ($matching.Count) { throw "Tournament Nomad exposes $optionName." }
            continue
        }
        if ($matching.Count -ne 1) { throw "Expected one $optionName in $($file.Name)." }
        $option = $matching[0].ParentNode
        $items = @($option.SelectNodes('DataProperty[@Name="m_enumItems"]/DataObject'))
        $expected = @($options[$optionName] | ForEach-Object { "multiplier_$_" })
        $actual = @($items | ForEach-Object { $_.SelectSingleNode('DataProperty[@Name="m_key"]').Value })
        $default = @($items | Where-Object { $_.SelectSingleNode('DataProperty[@Name="m_isDefaultValue"]').Value -eq 'true' })
        if (($actual -join ',') -ne ($expected -join ',') -or $default.Count -ne 1 -or
            $default[0].SelectSingleNode('DataProperty[@Name="m_key"]').Value -ne 'multiplier_1') {
            throw "Wrong choices or default for $optionName in $($file.Name)."
        }
    }
    $hasExtendedTreaty = $file.BaseName -in @('ags_game_mode', 'ags_koth')
    foreach ($duration in 90,120) {
        if (($keys.Value -contains "treaty_$duration") -ne $hasExtendedTreaty) {
            throw "Unexpected visibility of the $duration-minute treaty in $($file.Name)."
        }
    }
    if ($file.BaseName -eq 'ags_game_mode' -and $keys.Value -notcontains 'max_population_600') {
        throw 'Standard is missing the 600 maximum population option.'
    }
    if ($file.BaseName -eq 'ags_game_mode') {
        $villagers = $data.SelectSingleNode('//DataProperty[@Name="m_key" and @Value="option_match_setting_starting_villagers"]').ParentNode
        $values = @($villagers.SelectNodes('DataProperty[@Name="m_enumItems"]/DataObject'))
        $default = @($values | Where-Object { $_.SelectSingleNode('DataProperty[@Name="m_isDefaultValue"]').Value -eq 'true' })
        if ($default.Count -ne 1 -or $default[0].SelectSingleNode('DataProperty[@Name="m_key"]').Value -ne 'starting_villagers_default') {
            throw 'Standard should default to the civilisation prefab villager count.'
        }
        if ($values.Count -lt 2 -or -not $villagers.SelectSingleNode('.//DataProperty[@Name="m_key" and @Value="starting_villagers_6"]')) {
            throw 'Standard should retain an explicit six-villager option.'
        }
    }
}
if ($modes.Count -ne 5 -or $locales.Count -ne 6) {
    throw 'Expected five Game Modes and six localisations.'
}
Write-Output "Project checks passed for $($modes.Count) modes, $($locales.Count) locales and $($scars.Count) SCAR files."
