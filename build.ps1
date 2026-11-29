# VisualSubSync_Baguette : compile un projet Delphi 13 Community (par defaut VisualSubSync.dproj).
# L'edition Community n'a pas de compilateur en ligne de commande : on passe par l'IDE (bds -ns -b),
# fenetre reduite. Si l'IDE ouvre une boite de dialogue (ex. erreur de lecture de fiche), le script
# releve son texte et ferme l'IDE SANS cliquer sur rien (pour ne jamais laisser l'IDE modifier une fiche).
# Usage : .\build.ps1 [-Project chemin.dproj] [-Make] [-Release]   -> erreurs dans <projet>.err, exe dans bin\
# -Release : configuration Release (celle de l'installeur) ; sans : Debug. Le .dproj est remis tel quel apres.
param([switch]$Make, [switch]$Release, [string]$Project = "VisualSubSync.dproj", [int]$TimeoutSec = 900)
$ErrorActionPreference = "Stop"
Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices; using System.Collections.Generic;
public class BdsWin { public delegate bool P(IntPtr h, IntPtr l);
[DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
[DllImport("user32.dll")] static extern int GetWindowThreadProcessId(IntPtr h, out int pid);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr h, P p, IntPtr l);
[DllImport("user32.dll")] static extern IntPtr PostMessage(IntPtr h, int m, IntPtr w, IntPtr l);
[DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
[DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
public struct RECT { public int L, T, R, B; }
// Capture (PrintWindow) des boites de dialogue de l'IDE dans un PNG, pour lire leur message.
public static int Snap(int pid, string dir){ int n=0; EnumWindows((h,l)=>{int p; GetWindowThreadProcessId(h,out p);
 if(p==pid && IsWindowVisible(h)){ var c=new StringBuilder(256); GetClassName(h,c,256); if(Array.IndexOf(Dlg,c.ToString())>=0){ RECT r; GetWindowRect(h,out r);
  using(var bmp=new System.Drawing.Bitmap(Math.Max(1,r.R-r.L),Math.Max(1,r.B-r.T))){ using(var g=System.Drawing.Graphics.FromImage(bmp)){ var dc=g.GetHdc(); PrintWindow(h,dc,2); g.ReleaseHdc(dc);} bmp.Save(System.IO.Path.Combine(dir,"ide_dialog_"+(n++)+".png")); } } }
 return true;}, IntPtr.Zero); return n; }
// Notification de l'edition Community : simple information, on la ferme (equivalent de la croix).
public static List<string> CloseNotices(int pid){ var r=new List<string>(); EnumWindows((h,l)=>{int p; GetWindowThreadProcessId(h,out p);
 if(p==pid && IsWindowVisible(h)){ var c=new StringBuilder(256); GetClassName(h,c,256);
  if(c.ToString()=="TCENotificationDialog"){ r.Add("[notification Community fermee]");
   EnumChildWindows(h,(ch,ll)=>{var tt=new StringBuilder(2048); GetWindowText(ch,tt,2048); var cc=new StringBuilder(256); GetClassName(ch,cc,256); r.Add("    "+cc+": "+tt); return true;},IntPtr.Zero);
   PostMessage(h,0x0010,IntPtr.Zero,IntPtr.Zero);} }
 return true;}, IntPtr.Zero); return r; }
static readonly string[] Dlg = {"TReadErrorDlg","TMessageForm","#32770","TPackageErrorDlg","TErrorDlg"};
public static List<string> Dialogs(int pid){ var r=new List<string>(); EnumWindows((h,l)=>{int p; GetWindowThreadProcessId(h,out p);
 if(p==pid && IsWindowVisible(h)){ var c=new StringBuilder(256); GetClassName(h,c,256);
  if(Array.IndexOf(Dlg,c.ToString())>=0){ var t=new StringBuilder(1024); GetWindowText(h,t,1024); r.Add("["+c+"] "+t);
   EnumChildWindows(h,(ch,ll)=>{var tt=new StringBuilder(4096); GetWindowText(ch,tt,4096); if(tt.Length>0) r.Add("    "+tt); return true;},IntPtr.Zero);} }
 return true;}, IntPtr.Zero); return r; }
public static List<string> All(int pid){ var r=new List<string>(); EnumWindows((h,l)=>{int p; GetWindowThreadProcessId(h,out p);
 if(p==pid && IsWindowVisible(h)){ var c=new StringBuilder(256); GetClassName(h,c,256); var t=new StringBuilder(1024); GetWindowText(h,t,1024); r.Add("["+c+"] "+t);
  EnumChildWindows(h,(ch,ll)=>{ if(!IsWindowVisible(ch)) return true; var tt=new StringBuilder(512); GetWindowText(ch,tt,512); var cc=new StringBuilder(256); GetClassName(ch,cc,256); if(tt.Length>0) r.Add("    "+cc+": "+tt); return true;},IntPtr.Zero);} return true;}, IntPtr.Zero); return r; } }
"@ -ReferencedAssemblies System.Drawing.Common, System.Drawing.Primitives, System.Private.Windows.Core, System.Private.Windows.GdiPlus, System.Collections, System.Runtime.InteropServices, System.Runtime, System.Console, System.Linq
$bds = Join-Path ${env:ProgramFiles(x86)} "Embarcadero\Studio\37.0\bin\bds.exe"
$dir = $PSScriptRoot
$proj = if ([IO.Path]::IsPathRooted($Project)) { $Project } else { Join-Path $dir $Project }
$err = [IO.Path]::ChangeExtension($proj, ".err")
if (Test-Path $err) { Remove-Item $err }
$mode = if ($Make) { "-m" } else { "-b" }
# Release : la configuration par defaut du .dproj passe a Release le temps de la compilation
$projBytes = $null
if ($Release) {
  $projBytes = [IO.File]::ReadAllBytes($proj)
  $txt = [Text.Encoding]::UTF8.GetString($projBytes)
  $new = $txt.Replace("<Config Condition=""'`$(Config)'==''"">Debug</Config>", "<Config Condition=""'`$(Config)'==''"">Release</Config>")
  if ($new -eq $txt) { throw "configuration par defaut introuvable dans $proj" }
  [IO.File]::WriteAllBytes($proj, [Text.Encoding]::UTF8.GetBytes($new))
}
try {
# Le dialogue de progression "Build" attend un clic sur OK en cas d'erreur : on le masque pendant
# la compilation, puis on remet le reglage de l'utilisateur.
$cpKey = 'HKCU:\Software\Embarcadero\BDS\37.0\Compiling'
$cpOld = (Get-ItemProperty $cpKey -ErrorAction SilentlyContinue).'Show Compiler Progress'
Set-ItemProperty $cpKey -Name 'Show Compiler Progress' -Value 'False'
$sw = [Diagnostics.Stopwatch]::StartNew()
$p = Start-Process -FilePath $bds -ArgumentList "-ns", $mode, "`"$proj`"" -WorkingDirectory (Split-Path $proj) -WindowStyle Minimized -PassThru
$dialog = $null
while (-not $p.HasExited) {
  Start-Sleep -Milliseconds 1500
  $n = [BdsWin]::CloseNotices($p.Id); if ($n.Count -gt 0) { $n | Select-Object -First 15 }
  $d = [BdsWin]::Dialogs($p.Id)
  if ($d.Count -gt 0) { Start-Sleep -Milliseconds 800; $dialog = [BdsWin]::Dialogs($p.Id)
    $snapN = [BdsWin]::Snap($p.Id, $env:TEMP); if ($snapN) { $dialog += "    (capture) $env:TEMP\ide_dialog_0.png" }
    # texte des TLabel (non fenetres) : lu par UI Automation, sans rien cliquer
    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
    $pc = New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::ProcessIdProperty, $p.Id)
    foreach ($w in [Windows.Automation.AutomationElement]::RootElement.FindAll([Windows.Automation.TreeScope]::Children, $pc)) {
      foreach ($e in $w.FindAll([Windows.Automation.TreeScope]::Descendants, [Windows.Automation.Condition]::TrueCondition)) { if ($e.Current.Name) { $dialog += "    (uia) " + $e.Current.Name } } }
    Stop-Process -Id $p.Id -Force; break }
  if ($sw.Elapsed.TotalSeconds -gt $TimeoutSec) { "TIMEOUT - fenetres visibles de l'IDE :"; [BdsWin]::All($p.Id) | Select-Object -First 60; Stop-Process -Id $p.Id -Force; break }
}
} finally { if ($projBytes) { [IO.File]::WriteAllBytes($proj, $projBytes) } }
$sw.Stop()
if ($null -ne $cpOld) { Set-ItemProperty $cpKey -Name 'Show Compiler Progress' -Value $cpOld }
if ($dialog) { "BOITE DE DIALOGUE DE L'IDE (IDE ferme sans rien cliquer) :"; $dialog }
if (Test-Path $err) {
  $lines = Get-Content $err -Encoding UTF8
  $lines | Where-Object { $_ -match '\[(dcc32|BRCC32) (Error|Fatal Error|Fatal)\]|^Failed$|^(Success|Failed)|Elapsed' }
  "--- erreurs: " + ($lines | Where-Object { $_ -match '\[(dcc32|BRCC32) (Error|Fatal Error|Fatal)\]|^Failed$' }).Count + " | avertissements: " + ($lines | Where-Object { $_ -match '\[dcc32 Warning\]' }).Count + " | duree: " + [int]$sw.Elapsed.TotalSeconds + " s"
} else { "pas de fichier .err (duree " + [int]$sw.Elapsed.TotalSeconds + " s)" }
