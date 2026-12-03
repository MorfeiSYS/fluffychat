# SPDX-FileCopyrightText: 2019-Present Christian Kußowski
# SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
#
# SPDX-License-Identifier: AGPL-3.0-or-later

function Get-FluffyChatRepoRoot {
    param([string]$StartDir = $PSScriptRoot)
    $dir = (Resolve-Path $StartDir).Path
    while ($dir) {
        if (Test-Path (Join-Path $dir "pubspec.yaml")) {
            return $dir
        }
        $parent = Split-Path $dir -Parent
        if (-not $parent -or $parent -eq $dir) { break }
        $dir = $parent
    }
    throw "Repository root (pubspec.yaml) not found from $StartDir"
}

function Get-ExpectedFlutterVersion {
    param([string]$RepoRoot)
    $fvmrc = Join-Path $RepoRoot ".fvmrc"
    if (Test-Path $fvmrc) {
        $json = Get-Content $fvmrc -Raw | ConvertFrom-Json
        if ($json.flutter) { return [string]$json.flutter }
    }
    return $null
}

function Test-FlutterBat {
    param([string]$FlutterBat)
    if (-not (Test-Path $FlutterBat)) { return $false }
    try {
        & $FlutterBat --version 2>&1 | Out-Null
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

function Find-FlutterExecutable {
    param([string]$RepoRoot)

    $version = Get-ExpectedFlutterVersion -RepoRoot $RepoRoot
    $parent = Split-Path $RepoRoot -Parent

    $candidates = [System.Collections.Generic.List[string]]::new()
    if ($env:FLUTTER_ROOT) {
        $candidates.Add((Join-Path $env:FLUTTER_ROOT "bin\flutter.bat"))
    }
    if ($version) {
        $candidates.Add((Join-Path $parent "flutter-$version\bin\flutter.bat"))
        $candidates.Add((Join-Path $parent "fvm\versions\$version\bin\flutter.bat"))
    }
    $candidates.Add((Join-Path $parent "flutter-sdk\bin\flutter.bat"))
    $candidates.Add((Join-Path $parent "flutter\bin\flutter.bat"))

    $fromPath = (Get-Command flutter -ErrorAction SilentlyContinue).Source
    if ($fromPath) { $candidates.Add($fromPath) }

    foreach ($path in $candidates) {
        if (Test-FlutterBat $path) {
            return (Resolve-Path $path).Path
        }
    }

    $hint = @(
        "Flutter not found.",
        "Install Flutter $(if ($version) { $version } else { '(see .fvmrc)' }) and add bin to PATH, or clone to:",
        "  $(Join-Path $parent "flutter-$version")"
    ) -join "`n"
    throw $hint
}

function Initialize-WindowsBuildPath {
    param(
        [string]$FlutterBat,
        [switch]$RequireNasm
    )

    $flutterBin = Split-Path $FlutterBat -Parent
    $prepend = @($flutterBin)

    foreach ($nasmRoot in @(
        "${env:ProgramFiles}\NASM",
        "${env:ProgramFiles(x86)}\NASM"
    )) {
        if (-not (Test-Path $nasmRoot)) { continue }
        $nasmExe = Get-ChildItem $nasmRoot -Filter nasm.exe -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($nasmExe) {
            $prepend += $nasmExe.DirectoryName
            break
        }
    }

    if ($RequireNasm -and -not ($prepend.Count -gt 1)) {
        throw @(
            "NASM is required to build webcrypto (native assets).",
            "Install: winget install NASM.NASM"
        ) -join "`n"
    }

    $env:PATH = (($prepend + $env:PATH) -join ";")
}

function Write-BuildArtifactPaths {
    param(
        [string]$RepoRoot,
        [ValidateSet("Release", "Debug")]
        [string]$BuildMode = "Release"
    )

    $installerDir = Join-Path $RepoRoot "build\windows\installer"
    $setup = Join-Path $installerDir "fluffychat-windows-x64-setup.exe"
    $zip = Join-Path $installerDir "fluffychat-windows-x64.zip"
    $exe = Join-Path $RepoRoot "build\windows\x64\runner\$BuildMode\fluffychat.exe"

    Write-Host ""
    Write-Host "Build outputs:"
    if (Test-Path $exe) { Write-Host "  App:       $exe" }
    if (Test-Path $setup) { Write-Host "  Installer: $setup" }
    if (Test-Path $zip) { Write-Host "  Portable:  $zip" }
    Write-Host ""
}