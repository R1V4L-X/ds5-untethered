; SPDX-License-Identifier: GPL-3.0-or-later
; Inno Setup 6 (6.3 or newer) script for the DS5 Untethered installer. Built by tools\publish.ps1, which passes:
;   /DAppVersion=0.1.5              shown version (InformationalVersion)
;   /DAppVersionNumeric=0.1.5       file version of Setup.exe (Version)
;   /DStagingDir=<published folder> the self-contained app folder (with LICENSE, THIRD-PARTY-NOTICES.md, README.txt)
;   /DOutputDir=<artifacts folder>
; No absolute paths in here: everything else is relative to this script's folder.
;
; FORK NOTE (R1V4L-X/ds5-untethered, "combined installer" branch): unlike upstream, this installer also installs the
; two drivers DS5 Untethered needs (usbip-win2, HidHide), bundled as tools\installer\drivers\*.exe (fetched by
; tools\installer\fetch-drivers.ps1, run by publish.ps1 before ISCC; not committed, pinned by SHA-256). That needs
; administrator rights for the whole installer (PrivilegesRequired=admin below), which upstream deliberately avoids -
; see upstream's README and its app's own Setup page, which instead links to the two drivers' own release pages. Pick
; this fork only if you want one Setup.exe that does everything; upstream's own installer remains the per-user,
; no-admin option.

#ifndef AppVersion
  #error Pass /DAppVersion (run tools\publish.ps1)
#endif
#ifndef AppVersionNumeric
  #error Pass /DAppVersionNumeric (run tools\publish.ps1)
#endif
#ifndef StagingDir
  #error Pass /DStagingDir (run tools\publish.ps1)
#endif
#ifndef OutputDir
  #define OutputDir "..\..\artifacts"
#endif

#define AppName "DS5 Untethered"
#define AppExe "Kopru.App.exe"
; Held by every running copy (SingleInstance.MutexName in Kopru.Core; session namespace, no Global\ prefix).
#define AppMutex "DS5Untethered.Running"
; Held instead of AppMutex while the app hands over to this installer during an in-app update, until its process has
; ended (SingleInstance.UpdatingMutexName / HandOverToUpdate in Kopru.Core).
#define UpdatingMutex "DS5Untethered.Updating"
; HKCU Run value written by the app's "Start with Windows" (RunKeyStartupRegistration.ValueName).
#define RunKey "Software\Microsoft\Windows\CurrentVersion\Run"
#define RunValue "Untethered"
; The app's data folder (AppPaths.FolderName under %LOCALAPPDATA%).
#define DataFolder "Untethered"

[Setup]
; Fixed for every version: upgrades install over the previous one.
AppId={{4B19CEA3-5728-4B63-AA22-BC72FDA10B4B}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppName}
AppPublisherURL=https://github.com/Midzer00/ds5-untethered
AppSupportURL=https://github.com/Midzer00/ds5-untethered/issues
VersionInfoVersion={#AppVersionNumeric}
VersionInfoProductName={#AppName}
VersionInfoDescription={#AppName} Setup
; Fork change: admin, not lowest - this build also installs usbip-win2 and HidHide (both kernel drivers, both need it).
PrivilegesRequired=admin
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
UsePreviousAppDir=yes
LicenseFile={#StagingDir}\LICENSE
OutputDir={#OutputDir}
OutputBaseFilename=DS5-Untethered-{#AppVersion}-Setup
SetupIconFile=..\..\src\Kopru.App\Assets\icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2
SolidCompression=yes
; Light or dark like Windows. The logo (tools\installer\make-wizard-images.ps1 regenerates the images): the tall Welcome /
; Finished image is the logo on the app's graphite backdrop (a dark side panel in both appearances); the small top-right
; image is the controller mark on a transparent background (32-bit, straight alpha), so it fits the light or dark header.
; Every size Inno Setup documents for 100-250 % DPI; Setup picks the best fit.
WizardStyle=modern dynamic
WizardImageFile=wizard\WizardImage-164x314.bmp,wizard\WizardImage-192x386.bmp,wizard\WizardImage-246x459.bmp,wizard\WizardImage-273x556.bmp,wizard\WizardImage-328x604.bmp,wizard\WizardImage-355x700.bmp,wizard\WizardImage-410x797.bmp
WizardSmallImageFile=wizard\WizardSmall-55x55.bmp,wizard\WizardSmall-64x68.bmp,wizard\WizardSmall-83x80.bmp,wizard\WizardSmall-92x97.bmp,wizard\WizardSmall-110x106.bmp,wizard\WizardSmall-119x123.bmp,wizard\WizardSmall-138x140.bmp
WizardImageAlphaFormat=defined
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
; A running copy (from any folder) holds this mutex (SingleInstance in the app). Setup and the uninstaller ask the user
; to exit it from the tray first: Restart Manager would only hide it to the tray or kill it, and a killed app leaves the
; real controller hidden by HidHide. Exiting from the tray runs the app's shutdown (virtual controller unplugged, HidHide
; entries undone).
AppMutex={#AppMutex}
CloseApplications=no
RestartApplications=no

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[Messages]
en.SetupAppRunningError=%1 is running.%n%nRight-click its tray icon and choose Exit (this releases the controller), then click OK to continue, or Cancel to exit.
tr.SetupAppRunningError=%1 çalışıyor.%n%nSaat yanındaki simgesine sağ tıklayıp Çıkış'ı seçin (kumanda serbest bırakılır), sonra devam etmek için Tamam'a, çıkmak için İptal'e tıklayın.
en.UninstallAppRunningError=%1 is running.%n%nRight-click its tray icon and choose Exit (this releases the controller), then click OK to continue, or Cancel to exit.
tr.UninstallAppRunningError=%1 çalışıyor.%n%nSaat yanındaki simgesine sağ tıklayıp Çıkış'ı seçin (kumanda serbest bırakılır), sonra devam etmek için Tamam'a, çıkmak için İptal'e tıklayın.

[CustomMessages]
en.AppRunning=DS5 Untethered is running. Right-click its tray icon and choose Exit (this releases the controller), then click Retry.
tr.AppRunning=DS5 Untethered çalışıyor. Saat yanındaki simgesine sağ tıklayıp Çıkış'ı seçin (kumanda serbest bırakılır), sonra Yeniden Dene'ye tıklayın.
en.AppStillRunning=DS5 Untethered is still running. Exit it from the tray icon and run Setup again.
tr.AppStillRunning=DS5 Untethered hâlâ çalışıyor. Saat yanındaki simgesinden çıkıp kurulumu yeniden başlatın.
en.DeleteData=Also delete DS5 Untethered's settings, profiles and logs?
tr.DeleteData=DS5 Untethered'ın ayarları, profilleri ve günlükleri de silinsin mi?
en.DriversNote=DS5 Untethered was removed. The two drivers it used were left installed: if no other program needs them, you can remove "USBip" and "HidHide" in Windows Settings > Apps > Installed apps.
tr.DriversNote=DS5 Untethered kaldırıldı. Kullandığı iki sürücü kurulu bırakıldı: başka bir program kullanmıyorsa "USBip" ve "HidHide"ı Windows Ayarlar > Uygulamalar > Yüklü uygulamalar'dan kaldırabilirsiniz.
en.InstallingUsbIp=Installing the USBip driver (admin rights)...
tr.InstallingUsbIp=USBip sürücüsü kuruluyor (yönetici izni)...
en.InstallingHidHide=Installing the HidHide driver (admin rights)...
tr.InstallingHidHide=HidHide sürücüsü kuruluyor (yönetici izni)...
en.DriverRestartNeeded=One of the drivers this installer set up (USBip, HidHide) asks for a restart before DS5 Untethered can use it. Restart now, or later from the Start menu.
tr.DriverRestartNeeded=Bu kurulumun kurduğu sürücülerden biri (USBip, HidHide), DS5 Untethered kullanabilmeden önce yeniden başlatma istiyor. Şimdi ya da daha sonra Başlat menüsünden yeniden başlatabilirsiniz.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#StagingDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; Fork addition: the two driver installers (fetched by fetch-drivers.ps1, pinned by SHA-256; not left in {app}, only
; extracted to {tmp} for the [Run] entries below to use during install) and the helper that runs them with a bounded
; wait (see its own header comment: HidHide's silent install is documented to hang at its updater-registration step
; on some PCs).
Source: "drivers\USBip-x64.exe"; DestDir: "{tmp}"; Flags: dontcopy
Source: "drivers\HidHide-x64.exe"; DestDir: "{tmp}"; Flags: dontcopy
Source: "install-driver.ps1"; DestDir: "{tmp}"; Flags: dontcopy

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
; Fork addition: the two drivers, each only when not already installed (so a re-run or an update over an existing
; install does not run them again). install-driver.ps1 runs elevated (the whole installer already is, PrivilegesRequired
; above) and waits up to its own timeout rather than blocking forever; see its header comment.
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-driver.ps1"" -Exe ""{tmp}\USBip-x64.exe"" -Arguments ""/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-"" -TimeoutSec 150"; StatusMsg: "{cm:InstallingUsbIp}"; Flags: waituntilterminated runhidden; Check: ShouldInstallUsbIp
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-driver.ps1"" -Exe ""{tmp}\HidHide-x64.exe"" -Arguments ""/exenoui /qn /norestart"" -TimeoutSec 150"; StatusMsg: "{cm:InstallingHidHide}"; Flags: waituntilterminated runhidden; Check: ShouldInstallHidHide
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
; In-app update (always silent, /UPDATE=1): start the new version once its files are in place. An ordinary silent
; install (no /UPDATE=1) starts nothing, as before.
Filename: "{app}\{#AppExe}"; WorkingDir: "{app}"; Flags: nowait skipifnotsilent; Check: IsAppUpdate

[Code]
var
  UpdateInstalled: Boolean;
  DriversExtracted: Boolean;

// Fork addition: mirrors Kopru.Core.Setup.SystemCheck's own driver-presence check (its DriverPresent field) - the
// kernel service being registered, not the uninstall-registry entry, since that is the gate the app itself (and
// Windows) cares about. HKLM64 is correct even on a 32-bit process under WOW64 (not expected here: x64compatible only).
function UsbIpReady(): Boolean;
begin
  Result := RegKeyExists(HKLM64, 'SYSTEM\CurrentControlSet\Services\usbip2_ude');
end;

function HidHideReady(): Boolean;
begin
  Result := RegKeyExists(HKLM64, 'SYSTEM\CurrentControlSet\Services\HidHide');
end;

// Extracts the bundled driver installers and the helper script to {tmp} once, right before the [Run] entries that use
// them (dontcopy files are not extracted on their own). A Check callback is the first place in the usual flow where
// both are guaranteed to be needed, so it is done from there rather than from CurStepChanged.
procedure ExtractDriversOnce();
begin
  if DriversExtracted then
    Exit;
  ExtractTemporaryFile('USBip-x64.exe');
  ExtractTemporaryFile('HidHide-x64.exe');
  ExtractTemporaryFile('install-driver.ps1');
  DriversExtracted := True;
end;

// [Run]'s Check callbacks: extract the bundled files only once they are actually needed (a copy where both drivers
// are already present never touches them), then say whether that driver's [Run] entry should run at all.
function ShouldInstallUsbIp(): Boolean;
begin
  Result := not UsbIpReady();
  if Result then
    ExtractDriversOnce();
end;

function ShouldInstallHidHide(): Boolean;
begin
  Result := not HidHideReady();
  if Result then
    ExtractDriversOnce();
end;

// Inno Setup calls this by name at the end of a successful install to decide whether to offer/force a restart.
// Mirrors Kopru.Core.Setup.WindowsRestartProbe: a driver installer can leave Windows wanting a restart before the
// kernel service is fully usable (seen with both usbip-win2 and HidHide after a cold install).
function NeedsRestart(): Boolean;
var
  Renames: TArrayOfString;
  I: Integer;
begin
  Result := False;
  if RegKeyExists(HKLM64, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') or
     RegKeyExists(HKLM64, 'SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') then
  begin
    Result := True;
    Exit;
  end;
  if RegValueExists(HKLM64, 'SYSTEM\CurrentControlSet\Control\Session Manager', 'PendingFileRenameOperations') then
  begin
    if RegQueryMultiStringValue(HKLM64, 'SYSTEM\CurrentControlSet\Control\Session Manager', 'PendingFileRenameOperations', Renames) then
      for I := 0 to GetArrayLength(Renames) - 1 do
        if (Pos('usbip', Lowercase(Renames[I])) > 0) or (Pos('hidhide', Lowercase(Renames[I])) > 0) then
        begin
          Result := True;
          Exit;
        end;
  end;
end;

// In-app update: the app starts Setup with /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /NOCANCEL /UPDATE=1 after it has
// stopped the virtual controller (the same shutdown as Exit) and swapped its AppMutex for UpdatingMutex, which it holds
// until its process has ended. {param:UPDATE} reads "/UPDATE=1" from the command line.
function IsAppUpdate(): Boolean;
begin
  Result := ExpandConstant('{param:UPDATE|0}') = '1';
end;

// Waits while one of the mutexes exists, at most TimeoutMs. True: none is left.
function WaitWhileMutex(const Mutexes: String; TimeoutMs: Integer): Boolean;
var
  Waited: Integer;
begin
  Waited := 0;
  while CheckForMutexes(Mutexes) and (Waited < TimeoutMs) do
  begin
    Sleep(250);
    Waited := Waited + 250;
  end;
  Result := not CheckForMutexes(Mutexes);
end;

function InitializeSetup(): Boolean;
begin
  Result := True;
  // The app gives up AppMutex before it starts Setup; this only covers a slow hand-over, so a silent update never
  // meets the "is running" prompt (which cannot be answered while message boxes are suppressed).
  if IsAppUpdate() then
    WaitWhileMutex('{#AppMutex}', 30000);
end;

// AppMutex is checked when Setup starts; the app may have been started again since (e.g. from the Start menu), so it is
// checked once more right before files are replaced.
function WaitForAppExit(): Boolean;
begin
  Result := True;
  while CheckForMutexes('{#AppMutex}') do
  begin
    if MsgBox(CustomMessage('AppRunning'), mbError, MB_RETRYCANCEL) = IDCANCEL then
    begin
      Result := False;
      Exit;
    end;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if IsAppUpdate() then
  begin
    // The old copy is still closing: wait until its process is gone (it holds UpdatingMutex until then), plus a moment
    // for Windows to release its files. A copy started meanwhile (AppMutex again) stops the update.
    if not WaitWhileMutex('{#UpdatingMutex}', 60000) then
      Result := CustomMessage('AppStillRunning')
    else
    begin
      Sleep(1500);
      if CheckForMutexes('{#AppMutex}') then
        Result := CustomMessage('AppStillRunning');
    end;
  end
  else if not WaitForAppExit() then
    Result := CustomMessage('AppStillRunning');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssDone then
  begin
    UpdateInstalled := True;
    // Explains Inno Setup's own restart prompt, which follows this with its own generic wording; silent installs
    // (including the in-app update, which must not show message boxes) get the plain prompt only, no explanation.
    if NeedsRestart() and not WizardSilent() then
      MsgBox(CustomMessage('DriverRestartNeeded'), mbInformation, MB_OK);
  end;
end;

// An in-app update that stopped before installing (the old copy never closed, an error): start the copy that is there,
// so the user is not left without the app.
procedure DeinitializeSetup();
var
  Exe: String;
  ResultCode: Integer;
begin
  if IsAppUpdate() and not UpdateInstalled then
  begin
    try
      Exe := ExpandConstant('{app}\{#AppExe}');
      if FileExists(Exe) then
        Exec(Exe, '', ExtractFileDir(Exe), SW_SHOWNORMAL, ewNoWait, ResultCode);
    except
      // {app} is not known yet: nothing to start.
    end;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Command, DataDir: String;
begin
  if CurUninstallStep = usUninstall then
  begin
    // "Start with Windows": removed only when it points at this install (a copy elsewhere may own the value).
    if RegQueryStringValue(HKCU, '{#RunKey}', '{#RunValue}', Command) then
      if Pos(Lowercase(ExpandConstant('{app}\{#AppExe}')), Lowercase(Command)) > 0 then
        RegDeleteValue(HKCU, '{#RunKey}', '{#RunValue}');
  end;
  if CurUninstallStep = usPostUninstall then
  begin
    if not UninstallSilent() then
    begin
      DataDir := ExpandConstant('{localappdata}\{#DataFolder}');
      if DirExists(DataDir) then
        if MsgBox(CustomMessage('DeleteData') + #13#10#13#10 + DataDir, mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
          DelTree(DataDir, True, True, True);
      MsgBox(CustomMessage('DriversNote'), mbInformation, MB_OK);
    end;
  end;
end;
