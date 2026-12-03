# SPDX-FileCopyrightText: 2019-Present Christian Kußowski
# SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Optional one-time setup hints for Windows builds (run as Administrator if needed).

$ErrorActionPreference = "Stop"

. (Join-Path $PSScriptRoot "windows-build-env.ps1")

$repoRoot = Get-FluffyChatRepoRoot -StartDir $PSScriptRoot
$version = Get-ExpectedFlutterVersion -RepoRoot $repoRoot

Write-Host "FluffyChat Windows build prerequisites"
Write-Host "------------------------------------"
Write-Host ""

Write-Host "[1] Flutter $version (see .fvmrc)"
try {
    $flutter = Find-FlutterExecutable -RepoRoot $repoRoot
    Write-Host "    OK: $flutter"
} catch {
    Write-Host "    Missing. Example:"
    Write-Host "      git clone --depth 1 --branch $version https://github.com/flutter/flutter.git ""$(Split-Path $repoRoot -Parent)\flutter-$version"""
}

Write-Host ""
Write-Host "[2] Visual Studio 2022 with 'Desktop development with C++'"
$vsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vsWhere) {
    $vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
    if ($vs) { Write-Host "    OK: $vs" } else { Write-Host "    Missing VC++ workload" }
} else {
    Write-Host "    vswhere not found; install Visual Studio manually"
}

Write-Host ""
Write-Host "[3] Inno Setup 6 (ISCC.exe)"
$iscc = Get-ChildItem "${env:ProgramFiles(x86)}\Inno Setup*\ISCC.exe", "$env:ProgramFiles\Inno Setup*\ISCC.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($iscc) { Write-Host "    OK: $($iscc.FullName)" }
else {
    Write-Host "    Missing. Install: winget install JRSoftware.InnoSetup"
}

Write-Host ""
Write-Host "[4] NASM (native webcrypto build)"
$nasm = Get-ChildItem "${env:ProgramFiles}\NASM", "${env:ProgramFiles(x86)}\NASM" -Filter nasm.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($nasm) { Write-Host "    OK: $($nasm.FullName)" }
else { Write-Host "    Missing. Install: winget install NASM.NASM" }

Write-Host ""
Write-Host "Build installer:"
Write-Host "  .\scripts\build-windows-installer.ps1"
Write-Host ""