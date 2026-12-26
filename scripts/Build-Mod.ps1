#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$EditorPath,

    [string]$ProjectPath,

    [switch]$Install,

    [string]$LocalModsDirectory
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
    $destination = New-Item -Path (Join-Path $LocalModsDirectory $project.BaseName) -ItemType Directory -Force
    $installed = Join-Path $destination.FullName $package.Name
    Copy-Item -LiteralPath $package.FullName -Destination $installed -Force
    Write-Host "Installed $installed"
}
