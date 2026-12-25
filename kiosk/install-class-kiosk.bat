@echo off
rem Class kiosk installer. Double-click it. It asks for administrator permission.
rem The PowerShell part (below the marker line) is read from this same file.
chcp 65001 >nul
net session >nul 2>&1
if %errorlevel% neq 0 (
  rem The administrator account may not be able to open the Downloads folder of this user: run a copy from a shared folder.
  copy /y "%~f0" "%PUBLIC%\install-class-kiosk.bat" >nul 2>&1
  powershell -NoProfile -Command "Start-Process -FilePath '%PUBLIC%\install-class-kiosk.bat' -Verb RunAs"
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText('%~f0',[Text.Encoding]::UTF8); $i=$t.LastIndexOf('#PS'+'-START'); iex $t.Substring($i)"
echo.
pause
exit /b
#PS-START
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ---------------------------------------------------------------- settings
$UserName = 'כיתה'

# The only web sites the kiosk user can open (Edge). Everything else is blocked.
# (A site name covers all its pages and sub-sites.)
$AllowedPages = @(
  '1drv.ms',
  'accounts.google.co.il',
  'accounts.google.com',
  'canva.com',
  'd.docs.live.net',
  'docs.google.com',
  'id.rimon.net.il',
  'mail.google.com',
  'myaccount.google.com',
  'onedrive.live.com',
  'script.google.com',
  'workspace.google.com',
  'pshita.im'
)
$HomePage = 'https://docs.google.com/'

# The only programs the kiosk user can start from the desktop / Start menu.
$AllowedPrograms = @('EXCEL.EXE', 'WINWORD.EXE', 'POWERPNT.EXE', 'msedge.exe', 'explorer.exe', 'ClassKioskPassword.exe')

# The small "שינוי סיסמה" program (made on this computer): the user changes
# his own password with it (the old password is needed). Ctrl+Alt+Del ->
# "שנה סיסמה" works too.
$ToolsDir = Join-Path $env:ProgramData 'ClassKiosk'
$PasswordExe = Join-Path $ToolsDir 'ClassKioskPassword.exe'
$PasswordSource = @'
using System;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Windows.Forms;
public static class ClassKioskPassword {
  [DllImport("netapi32.dll", CharSet = CharSet.Unicode)]
  static extern int NetUserChangePassword(string domain, string user, string oldPass, string newPass);
  static TextBox Box(Form f, string label, int y) {
    var l = new Label { Text = label, Left = 20, Top = y, Width = 340, Font = new Font("Segoe UI", 11) };
    var t = new TextBox { Left = 20, Top = y + 26, Width = 340, UseSystemPasswordChar = true, Font = new Font("Segoe UI", 12) };
    f.Controls.Add(l); f.Controls.Add(t);
    return t;
  }
  static void Msg(string text, MessageBoxIcon icon) {
    MessageBox.Show(text, "\u05e9\u05d9\u05e0\u05d5\u05d9 \u05e1\u05d9\u05e1\u05de\u05d4", MessageBoxButtons.OK, icon, MessageBoxDefaultButton.Button1, MessageBoxOptions.RtlReading | MessageBoxOptions.RightAlign);
  }
  [STAThread]
  public static void Main() {
    Application.EnableVisualStyles();
    var f = new Form { Text = "\u05e9\u05d9\u05e0\u05d5\u05d9 \u05e1\u05d9\u05e1\u05de\u05d4", Width = 400, Height = 330, RightToLeft = RightToLeft.Yes, RightToLeftLayout = true,
      FormBorderStyle = FormBorderStyle.FixedDialog, MaximizeBox = false, MinimizeBox = false, StartPosition = FormStartPosition.CenterScreen };
    var oldBox = Box(f, "\u05d4\u05e1\u05d9\u05e1\u05de\u05d4 \u05d4\u05e0\u05d5\u05db\u05d7\u05d9\u05ea", 15);
    var newBox = Box(f, "\u05e1\u05d9\u05e1\u05de\u05d4 \u05d7\u05d3\u05e9\u05d4", 80);
    var againBox = Box(f, "\u05e9\u05d5\u05d1 \u05d0\u05ea \u05d4\u05e1\u05d9\u05e1\u05de\u05d4 \u05d4\u05d7\u05d3\u05e9\u05d4", 145);
    var ok = new Button { Text = "\u05e9\u05d9\u05e0\u05d5\u05d9", Left = 20, Top = 220, Width = 120, Height = 36, Font = new Font("Segoe UI", 11) };
    f.Controls.Add(ok);
    f.AcceptButton = ok;
    ok.Click += (s, e) => {
      if (newBox.Text.Length == 0) { Msg("\u05dc\u05d0 \u05d4\u05d5\u05e7\u05dc\u05d3\u05d4 \u05e1\u05d9\u05e1\u05de\u05d4 \u05d7\u05d3\u05e9\u05d4.", MessageBoxIcon.Warning); return; }
      if (newBox.Text != againBox.Text) { Msg("\u05e9\u05ea\u05d9 \u05d4\u05e1\u05d9\u05e1\u05de\u05d0\u05d5\u05ea \u05d4\u05d7\u05d3\u05e9\u05d5\u05ea \u05dc\u05d0 \u05d6\u05d4\u05d5\u05ea.", MessageBoxIcon.Warning); return; }
      int r = NetUserChangePassword(null, Environment.UserName, oldBox.Text, newBox.Text);
      if (r == 0) { Msg("\u05d4\u05e1\u05d9\u05e1\u05de\u05d4 \u05e9\u05d5\u05e0\u05ea\u05d4. \u05de\u05d4\u05db\u05e0\u05d9\u05e1\u05d4 \u05d4\u05d1\u05d0\u05d4 \u05e0\u05db\u05e0\u05e1\u05d9\u05dd \u05e2\u05dd \u05d4\u05e1\u05d9\u05e1\u05de\u05d4 \u05d4\u05d7\u05d3\u05e9\u05d4.", MessageBoxIcon.Information); f.Close(); return; }
      if (r == 86) Msg("\u05d4\u05e1\u05d9\u05e1\u05de\u05d4 \u05d4\u05e0\u05d5\u05db\u05d7\u05d9\u05ea \u05e9\u05d2\u05d5\u05d9\u05d4.", MessageBoxIcon.Error);
      else if (r == 2245) Msg("\u05d4\u05e1\u05d9\u05e1\u05de\u05d4 \u05d4\u05d7\u05d3\u05e9\u05d4 \u05dc\u05d0 \u05de\u05ea\u05d0\u05d9\u05de\u05d4 \u05dc\u05db\u05dc\u05dc\u05d9\u05dd \u05e9\u05dc \u05d4\u05de\u05d7\u05e9\u05d1 (\u05d0\u05d5\u05e8\u05da, \u05d0\u05d5 \u05e1\u05d9\u05e1\u05de\u05d4 \u05e9\u05db\u05d1\u05e8 \u05d4\u05d9\u05d9\u05ea\u05d4).", MessageBoxIcon.Error);
      else Msg("\u05e9\u05d9\u05e0\u05d5\u05d9 \u05d4\u05e1\u05d9\u05e1\u05de\u05d4 \u05e0\u05db\u05e9\u05dc (\u05e7\u05d5\u05d3 " + r + ").", MessageBoxIcon.Error);
    };
    Application.Run(f);
  }
}
'@

function Show-Box($text, $buttons = 'OK', $icon = 'Information') {
  $opts = [System.Windows.Forms.MessageBoxOptions]::RtlReading -bor [System.Windows.Forms.MessageBoxOptions]::RightAlign
  return [System.Windows.Forms.MessageBox]::Show($text, 'משתמש קיוסק לכיתה', $buttons, $icon, 'Button1', $opts)
}

function Set-KioskReg($sub, $name, $value, $kind = 'DWord') {
  $p = "Registry::HKEY_USERS\ClassKioskTmp\$sub"
  if (-not (Test-Path -LiteralPath $p)) { New-Item -Path $p -Force | Out-Null }
  New-ItemProperty -LiteralPath $p -Name $name -Value $value -PropertyType $kind -Force | Out-Null
}

function Set-KioskList($sub, $items) {
  $p = "Registry::HKEY_USERS\ClassKioskTmp\$sub"
  if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force }
  New-Item -Path $p -Force | Out-Null
  $i = 1
  foreach ($it in $items) {
    New-ItemProperty -LiteralPath $p -Name ([string]$i) -Value $it -PropertyType String -Force | Out-Null
    $i++
  }
}

function Find-AppPath($exe) {
  foreach ($root in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths') {
    $k = Join-Path $root $exe
    if (Test-Path $k) {
      $v = (Get-ItemProperty $k).'(default)'
      if ($v -and (Test-Path ($v.Trim('"')))) { return $v.Trim('"') }
    }
  }
  return $null
}

function New-Shortcut($file, $target, $arguments) {
  $sh = New-Object -ComObject WScript.Shell
  $lnk = $sh.CreateShortcut($file)
  $lnk.TargetPath = $target
  if ($arguments) { $lnk.Arguments = $arguments }
  $lnk.Save()
}

try {
  $listText = ($AllowedPages | ForEach-Object { '  ' + $_ }) -join "`n"
  $existing = Get-LocalUser -Name $UserName -ErrorAction SilentlyContinue
  $what = "  • אקסל, וורד ופאוור פוינט`n  • שינוי הסיסמה שלו (עם הסיסמה הקודמת)`n  • דפדפן Edge, עם גישה רק לאתרים האלה:`n$listText"
  if ($existing) {
    $ask = "המשתמש ""$UserName"" כבר קיים: הוא לא נוצר מחדש, והסיסמה שלו לא משתנה. רק ההגבלות שלו יתעדכנו - הוא יוכל להפעיל רק:`n$what`n`n(לפני כן צריך להתנתק ממנו.)`n`nלהמשיך?"
  } else {
    $ask = "ייווצר משתמש מקומי בשם ""$UserName"" (משתמש רגיל, לא מנהל), שיוכל להפעיל רק:`n$what`n`nלהמשיך?"
  }
  if ((Show-Box $ask 'YesNo' 'Question') -ne 'Yes') { return }

  if (-not $existing) {
    $cred = Get-Credential -UserName $UserName -Message "בחרו סיסמה לחשבון ""$UserName"" (שם המשתמש לא ישתנה)"
    if (-not $cred -or $cred.Password.Length -eq 0) { Show-Box 'לא הוזנה סיסמה. ההתקנה בוטלה.' 'OK' 'Warning'; return }
    New-LocalUser -Name $UserName -Password $cred.Password -FullName $UserName -Description 'חשבון קיוסק לכיתה' -PasswordNeverExpires | Out-Null
    Write-Host 'User created.'
  } else {
    Write-Host 'User already exists - updating its restrictions (password is not changed).'
  }

  # the user may change his own password (with the old one)
  Set-LocalUser -Name $UserName -UserMayChangePassword $true

  # a regular user, never an administrator
  $usersGroup = Get-LocalGroup -SID 'S-1-5-32-545'
  $adminsGroup = Get-LocalGroup -SID 'S-1-5-32-544'
  if (-not (Get-LocalGroupMember -Group $usersGroup -ErrorAction SilentlyContinue | Where-Object { $_.Name -like "*\$UserName" })) {
    Add-LocalGroupMember -Group $usersGroup -Member $UserName
  }
  if (Get-LocalGroupMember -Group $adminsGroup -ErrorAction SilentlyContinue | Where-Object { $_.Name -like "*\$UserName" }) {
    Remove-LocalGroupMember -Group $adminsGroup -Member $UserName
  }

  # the user's profile folder (made now, so the restrictions are there before the first sign-in)
  Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class ClassKioskUserEnv {
  [DllImport("userenv.dll", CharSet = CharSet.Unicode)]
  public static extern int CreateProfile([MarshalAs(UnmanagedType.LPWStr)] string pszUserSid, [MarshalAs(UnmanagedType.LPWStr)] string pszUserName, [Out][MarshalAs(UnmanagedType.LPWStr)] StringBuilder pszProfilePath, uint cchProfilePath);
}
'@
  $sid = (Get-LocalUser -Name $UserName).SID.Value
  $sb = New-Object System.Text.StringBuilder 260
  $hr = [ClassKioskUserEnv]::CreateProfile($sid, $UserName, $sb, 260)
  if ($hr -ne 0 -and $hr -ne -2147024713) { throw "CreateProfile failed: $hr" }
  $profile = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\$sid").ProfileImagePath
  if (-not (Test-Path -LiteralPath "$profile\NTUSER.DAT")) { throw "No profile found for $UserName" }

  # ------------------------------------------------ restrictions (only for this user)
  & reg.exe load 'HKU\ClassKioskTmp' "$profile\NTUSER.DAT" | Out-Null
  if ($LASTEXITCODE -ne 0) { throw 'Could not open the user settings (is the user signed in? sign out first).' }
  try {
    $exp = 'Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'
    Set-KioskReg $exp 'RestrictRun' 1
    Set-KioskList "$exp\RestrictRun" $AllowedPrograms
    Set-KioskReg $exp 'NoRun' 1
    Set-KioskReg $exp 'NoControlPanel' 1
    $sys = 'Software\Microsoft\Windows\CurrentVersion\Policies\System'
    Set-KioskReg $sys 'DisableTaskMgr' 1
    Set-KioskReg $sys 'DisableRegistryTools' 1
    Set-KioskReg $sys 'DisableChangePassword' 0
    Set-KioskReg 'Software\Policies\Microsoft\Windows\System' 'DisableCMD' 1

    $edge = 'Software\Policies\Microsoft\Edge'
    Set-KioskList "$edge\URLBlocklist" @('*', 'edge://*', 'file://*', 'view-source:*', 'javascript:*', 'chrome://*')
    Set-KioskList "$edge\URLAllowlist" $AllowedPages
    Set-KioskReg $edge 'DeveloperToolsAvailability' 2
    Set-KioskReg $edge 'InPrivateModeAvailability' 1
    Set-KioskReg $edge 'BrowserGuestModeEnabled' 0
    Set-KioskReg $edge 'BrowserAddProfileEnabled' 0
    Set-KioskReg $edge 'DownloadRestrictions' 3
    Set-KioskReg $edge 'HomepageLocation' $HomePage 'String'
    Set-KioskReg $edge 'HomepageIsNewTabPage' 0
    Set-KioskReg $edge 'NewTabPageLocation' $HomePage 'String'
    Set-KioskReg $edge 'RestoreOnStartup' 4
    Set-KioskList "$edge\RestoreOnStartupURLs" @($HomePage)
    Set-KioskList "$edge\ExtensionInstallBlocklist" @('*')
  } finally {
    [gc]::Collect(); [gc]::WaitForPendingFinalizers()
    $ErrorActionPreference = 'Continue'
    for ($i = 0; $i -lt 5; $i++) {
      & reg.exe unload 'HKU\ClassKioskTmp' 2>&1 | Out-Null
      if ($LASTEXITCODE -eq 0) { break }
      Start-Sleep -Seconds 1
    }
    $ErrorActionPreference = 'Stop'
  }

  # ------------------------------------------------ shortcuts
  # No desktop shortcuts: those of earlier versions are removed. Google Docs
  # (the home page) still opens by itself at sign-in.
  $desktop = Join-Path $profile 'Desktop'
  $startup = Join-Path $profile 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup'
  New-Item -ItemType Directory -Force -Path $startup | Out-Null
  foreach ($old in 'Excel.lnk', 'Google Docs.lnk', 'Excel ב-OneDrive.lnk', 'כיתה ז.lnk', 'הנוסע המתמיד ז1.lnk', 'משוב מורים.lnk', 'pshita.lnk') {
    Remove-Item -LiteralPath (Join-Path $desktop $old) -Force -ErrorAction SilentlyContinue
    if ($old -ne 'Google Docs.lnk') { Remove-Item -LiteralPath (Join-Path $startup $old) -Force -ErrorAction SilentlyContinue }
  }
  $edgeExe = Find-AppPath 'msedge.exe'
  $notes = @()
  # "שינוי סיסמה": the program is made here, and a shortcut on the desktop.
  try {
    New-Item -ItemType Directory -Force -Path $ToolsDir | Out-Null
    Remove-Item -LiteralPath $PasswordExe -Force -ErrorAction SilentlyContinue
    Add-Type -TypeDefinition $PasswordSource -Language CSharp -OutputAssembly $PasswordExe -OutputType WindowsApplication -ReferencedAssemblies 'System.Windows.Forms', 'System.Drawing'
    New-Item -ItemType Directory -Force -Path $desktop | Out-Null
    New-Shortcut (Join-Path $desktop 'שינוי סיסמה.lnk') $PasswordExe ''
  } catch {
    $notes += ('קיצור הדרך לשינוי סיסמה לא נוצר: ' + $_.Exception.Message + "`nאפשר לשנות סיסמה עם Ctrl+Alt+Del ← שנה סיסמה.")
  }
  if ($edgeExe) { New-Shortcut (Join-Path $startup 'Google Docs.lnk') $edgeExe $HomePage }
  else { $notes += 'Edge לא נמצא במחשב.' }

  $done = "הסתיים. המשתמש ""$UserName"" מוכן (אקסל, וורד, פאוור פוינט, Edge ושינוי סיסמה).`n`nכדי לבדוק: התנתקו, והתחברו אליו."
  if ($notes.Count) { $done += "`n`n" + ($notes -join "`n") }
  Show-Box $done 'OK' 'Information' | Out-Null
} catch {
  Show-Box ("ההתקנה נכשלה:`n" + $_.Exception.Message + "`n`nבשורה: " + $_.InvocationInfo.Line.Trim()) 'OK' 'Error' | Out-Null
}
