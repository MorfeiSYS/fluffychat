# SPDX-FileCopyrightText: 2019-Present Christian Kußowski
# SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Builds the Windows installer (wrapper). Prefer build-windows-installer.ps1.

param(
    [switch]$Clean
)

$ErrorActionPreference = "Stop"

$invokeParams = @{}
if ($Clean) { $invokeParams.Clean = $true }

& (Join-Path $PSScriptRoot "build-windows-installer.ps1") @invokeParams