#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$assets = Join-Path $root 'assets'
$descriptor = Join-Path $root 'Advanced Settings.aoe4mod'
[xml]$project = Get-Content -LiteralPath $descriptor -Raw
$projectId = [guid]$project.Mod.ID
$guidText = $projectId.ToString('N')
$bytes = $projectId.ToByteArray()
[xml]$burn = Get-Content -LiteralPath (Join-Path $assets '_default.burnproj') -Raw
if ($burn.SelectSingleNode('//*[local-name()="NiceName"]').InnerText -ne $guidText) {
    throw 'The archive GUID does not match the project GUID.'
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
        $modParts = @(0..3 | ForEach-Object { [BitConverter]::ToUInt32($bytes, 4 * $_) })
        if (($owner -join ',') -eq ($modParts -join ',')) {
            $key = $loc.SelectSingleNode('DataProperty[@Name="m_locStringKey"]').Value
            if (-not $localeIds.en.ContainsKey($key)) {
                throw "Missing English localisation key $key in $($file.Name)."
            }
        }
    }
    if ($file.Name -eq 'mod.rdo') { continue }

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
Write-Output "Project checks passed for $($modes.Count) modes, $($locales.Count) locales and $($scars.Count) SCAR files."
