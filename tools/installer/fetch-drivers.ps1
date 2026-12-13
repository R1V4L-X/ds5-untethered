# SPDX-License-Identifier: GPL-3.0-or-later
# Downloads the two driver installers this fork bundles (usbip-win2, HidHide), pinned to an exact
# version and checked against their SHA-256, into tools\installer\drivers\. Run by tools\publish.ps1
# before ISCC; DS5Untethered.iss reads the files from there (not committed: about 33 MB together).
#
# To bundle a newer driver release: update $Drivers below (Url, Sha256) and re-run. Get a release's
# SHA-256 from its own page or with:
#   (Get-FileHash <file> -Algorithm SHA256).Hash
param([switch]$Force)
$ErrorActionPreference = 'Stop'

$Drivers = @(
    @{
        Name   = 'USBip-x64.exe'
        Url    = 'https://github.com/vadimgrn/usbip-win2/releases/download/v.0.9.8.1/USBip-0.9.8.1-x64.exe'
        Sha256 = '38CAD6D4432B52D5BB9409D9AD03B72FDFFC4ADA4CD3A48FBECA1A2752A8518A'
    }
    @{
        Name   = 'HidHide-x64.exe'
        Url    = 'https://github.com/nefarius/HidHide/releases/download/v1.5.230.0/HidHide_1.5.230_x64.exe'
        Sha256 = 'F4BBBCB82E6258641B887C74BC81C4C5F66E4AA811808DFC304347687B7605F6'
    }
)

$dir = Join-Path $PSScriptRoot 'drivers'
New-Item -ItemType Directory -Force $dir | Out-Null
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'

foreach ($d in $Drivers) {
    $dest = Join-Path $dir $d.Name
    if ((Test-Path -LiteralPath $dest) -and -not $Force) {
        $have = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
        if ($have -eq $d.Sha256) { Write-Host "$($d.Name): already here, hash OK"; continue }
        Write-Host "$($d.Name): here but hash does not match, re-downloading"
    }
    Write-Host "$($d.Name): downloading from $($d.Url)"
    Invoke-WebRequest $d.Url -OutFile $dest -UseBasicParsing -TimeoutSec 300
    $got = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
    if ($got -ne $d.Sha256) {
        Remove-Item -LiteralPath $dest -Force
        throw "$($d.Name): SHA-256 mismatch (got $got, expected $($d.Sha256)); not a file we pinned, removed"
    }
    Write-Host "$($d.Name): OK ($got)"
}
