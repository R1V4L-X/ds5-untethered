# SPDX-License-Identifier: GPL-3.0-or-later
# Runs a bundled driver installer (usbip-win2 or HidHide) silently, elevated, with a bounded wait
# instead of blocking forever: HidHide's silent install (/exenoui /qn) is documented to hang at its
# updater-registration step on some PCs after the driver itself is already in place (nefarius/HidHide
# asks about it; jc-sw-git/Arcadia#274 saw it on about half of GitHub's Windows runners). We do not
# kill it - a killed MSI custom action can leave Windows Installer in a bad state - we only stop
# waiting and let DS5Untethered.iss's own Ready check (service registered) decide what to tell the
# user. Called from DS5Untethered.iss's [Run] section, which already runs as administrator.
param(
    [Parameter(Mandatory)][string]$Exe,
    [Parameter(Mandatory)][string]$Arguments,
    [int]$TimeoutSec = 150
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Exe)) { throw "driver installer not found: $Exe" }

Write-Host "starting: `"$Exe`" $Arguments"
$p = Start-Process -FilePath $Exe -ArgumentList $Arguments -PassThru
if ($p.WaitForExit($TimeoutSec * 1000)) {
    Write-Host "finished, exit code $($p.ExitCode)"
    exit $p.ExitCode
}
Write-Host "did not finish within ${TimeoutSec}s; the driver is most likely already installed by this point (only its"
Write-Host "own updater-registration step is slow or stuck on some PCs) - leaving it running in the background rather"
Write-Host "than stopping it mid-install, and moving on. DS5 Untethered's own Setup page will say if anything is"
Write-Host "still missing."
exit 0
