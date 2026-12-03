# SPDX-FileCopyrightText: 2019-Present Christian Kußowski
# SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Full Windows release build + Inno Setup installer + portable zip.
# Run from anywhere; requires Visual Studio (Desktop C++), Inno Setup, NASM.
#
# Example:
#   .\scripts\build-windows-installer.ps1
#   .\scripts\build-windows-installer.ps1 -Clean
#   .\scripts\build-windows-installer.ps1 -FlutterBat B:\CODE\flutter-3.50.1\bin\flutter.bat

param(
    [ValidateSet("Release", "Debug")]
    [string]$BuildMode = "Release",

    [string]$FlutterBat,

    [switch]$SkipPubGet,
    [switch]$SkipPackage,
    [switch]$Clean,

    [switch]$AllowMissingNasm
)

$ErrorActionPreference = "Stop"

. (Join-Path $PSScriptRoot "windows-build-env.ps1")

$repoRoot = Get-FluffyChatRepoRoot -StartDir $PSScriptRoot
Set-Location $repoRoot

if (-not $FlutterBat) {
    $FlutterBat = Find-FlutterExecutable -RepoRoot $repoRoot
} elseif (-not (Test-FlutterBat $FlutterBat)) {
    throw "Invalid -FlutterBat: $FlutterBat"
}

Initialize-WindowsBuildPath -FlutterBat $FlutterBat -RequireNasm:(-not $AllowMissingNasm)

$expected = Get-ExpectedFlutterVersion -RepoRoot $repoRoot
if ($expected) {
    Write-Host "Expected Flutter ( .fvmrc ): $expected"
}
Write-Host "Using Flutter: $FlutterBat"
& $FlutterBat --version
Write-Host "Working directory: $repoRoot"
Write-Host ""

if (-not $SkipPubGet) {
    Write-Host "==> flutter pub get"
    & $FlutterBat pub get
    if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed with exit code $LASTEXITCODE" }
}

if ($Clean) {
    Write-Host "==> flutter clean"
    & $FlutterBat clean
    if ($LASTEXITCODE -ne 0) { throw "flutter clean failed with exit code $LASTEXITCODE" }
}

$buildFlag = switch ($BuildMode) {
    "Release" { "--release" }
    "Debug" { "--debug" }
}

Write-Host "==> flutter build windows $buildFlag"
& $FlutterBat "build" "windows" $buildFlag
if ($LASTEXITCODE -ne 0) { throw "flutter build windows failed with exit code $LASTEXITCODE" }

if (-not $SkipPackage) {
    Write-Host "==> package-windows.ps1"
    & (Join-Path $PSScriptRoot "package-windows.ps1") -BuildMode $BuildMode
}

Write-BuildArtifactPaths -RepoRoot $repoRoot -BuildMode $BuildMode