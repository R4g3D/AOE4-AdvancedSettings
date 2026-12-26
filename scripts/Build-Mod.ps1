#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$EditorPath,

    [string]$ProjectPath,

    [switch]$Install,

    [string]$LocalModsDirectory,

    [string]$ReleaseDirectory
)

$ErrorActionPreference = 'Stop'
$repository = Split-Path -Parent $PSScriptRoot
$editor = Get-Item -LiteralPath $EditorPath
if ($editor.PSIsContainer -or $editor.Name -ne 'EssenceEditor.exe') {
    throw 'EditorPath must point to the installed EssenceEditor.exe.'
}

if ($ProjectPath) {
    $project = Get-Item -LiteralPath $ProjectPath
} else {
    $projects = @(Get-ChildItem -LiteralPath $repository -Filter '*.aoe4mod' -File)
    if ($projects.Count -ne 1) {
        throw 'Specify ProjectPath when the repository does not contain exactly one .aoe4mod file.'
    }
    $project = $projects[0]
}
if ($project.PSIsContainer -or $project.Extension -ne '.aoe4mod') {
    throw 'ProjectPath must point to an .aoe4mod project file.'
}

[xml]$definition = [IO.File]::ReadAllText($project.FullName)
$modId = [guid]$definition.Mod.ID
if ($ReleaseDirectory) {
    $assetDirectory = Join-Path $project.DirectoryName $definition.Mod.DataGenericPath
    $settings = [IO.File]::ReadAllText((Join-Path $assetDirectory 'scar/ags_global_settings.scar'))
    $releaseVersion = [regex]::Match($settings, '(?m)^AGS_GLOBAL_SETTINGS_BUILD = "((?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*))"\r?$')
    if (-not $releaseVersion.Success) {
        throw 'A release package requires a stable version in AGS_GLOBAL_SETTINGS_BUILD.'
    }
}

if ($Install -and -not $LocalModsDirectory) {
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $gameProfiles = @((Join-Path $documents 'My Games\Age of Empires IV'))
    if ($env:OneDrive) {
        $gameProfiles += Join-Path $env:OneDrive 'Documents\My Games\Age of Empires IV'
    }
    $games = @($gameProfiles | Select-Object -Unique | Where-Object {
        Test-Path -LiteralPath $_ -PathType Container
    })
    if ($games.Count -ne 1) {
        throw 'Specify LocalModsDirectory using the active game profile mods\extension\local directory.'
    }
    $LocalModsDirectory = Join-Path $games[0] 'mods\extension\local'
}

$buildName = '{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss-fff'), $PID
$buildRoot = Join-Path $repository "cache\build\$buildName"
$output = Join-Path $buildRoot 'output'
$intermediate = Join-Path $buildRoot 'intermediate'
$log = Join-Path $buildRoot 'burn.log'
New-Item -ItemType Directory -Path $output, $intermediate | Out-Null

$argumentFormat = '--build_mod "{0}" --build_path "{1}" --intermediate_path "{2}" --burn_log_path "{3}" --no_burn_window --auto_close_burn_window'
$arguments = $argumentFormat -f $project.FullName, $output, $intermediate, $log
$editorProcess = @{
    FilePath = $editor.FullName
    WorkingDirectory = $editor.DirectoryName
    ArgumentList = $arguments
    WindowStyle = 'Hidden'
    Wait = $true
    PassThru = $true
}
$process = Start-Process @editorProcess

$packages = @(Get-ChildItem -LiteralPath $output -Filter '*.sga' -File -Recurse)
if ($process.ExitCode -ne 0 -or $packages.Count -ne 1 -or $packages[0].Length -eq 0) {
    throw "Content Editor exited with code $($process.ExitCode) and produced $($packages.Count) package(s). Burn log path $log"
}

$package = $packages[0]
Write-Host "Built $($package.FullName)"
Write-Host "Burn log $log"

if ($Install) {
    $installName = '{0} ({1})' -f $project.BaseName, $modId.ToString('N').Substring(0, 8)
    $destination = New-Item -Path (Join-Path $LocalModsDirectory $installName) -ItemType Directory -Force
    $installed = Join-Path $destination.FullName $package.Name
    Copy-Item -LiteralPath $package.FullName -Destination $installed -Force
    Write-Host "Installed $installed"
}

if ($ReleaseDirectory) {
    $release = New-Item -Path $ReleaseDirectory -ItemType Directory -Force
    $releaseName = '{0}-v{1}.sga' -f $package.BaseName, $releaseVersion.Groups[1].Value
    $releasePath = Join-Path $release.FullName $releaseName
    Copy-Item -LiteralPath $package.FullName -Destination $releasePath
    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $releasePath).Hash.ToLowerInvariant()
    [IO.File]::WriteAllText("$releasePath.sha256", "$hash  $releaseName`n", [Text.Encoding]::ASCII)
    Write-Host "Release package $releasePath"
}
