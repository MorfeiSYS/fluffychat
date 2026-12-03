# SPDX-FileCopyrightText: 2019-Present Christian Kußowski
# SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Alias: flutter build windows --release only (no installer).

param(
    [string]$FlutterBat,
    [switch]$SkipPubGet,
    [switch]$Clean
)

$ErrorActionPreference = "Stop"

$params = @{
    BuildMode = "Release"
    SkipPackage = $true
}
if ($FlutterBat) { $params.FlutterBat = $FlutterBat }
if ($SkipPubGet) { $params.SkipPubGet = $true }
if ($Clean) { $params.Clean = $true }

& (Join-Path $PSScriptRoot "build-windows-installer.ps1") @params