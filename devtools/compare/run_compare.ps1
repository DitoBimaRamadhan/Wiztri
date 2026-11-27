# Perbandingan angka Wiztri vs WizTree (mode MFT, butuh Administrator).
# Pakai:  powershell -ExecutionPolicy Bypass -File run_compare.ps1 -Root "d:\Website" -WorkDir "out"
param(
  [Parameter(Mandatory=$true)][string]$Root,
  [Parameter(Mandatory=$true)][string]$WorkDir
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$WZ = "C:\Program Files\WizTree\WizTree64.exe"
$Scan = Resolve-Path (Join-Path $here "..\..\rust-scanner\target\x86_64-pc-windows-gnu\release\wiztri-scan.exe")
New-Item -ItemType Directory -Force $WorkDir | Out-Null
$status = Join-Path $WorkDir "status.txt"
"root=$Root" | Out-File $status -Encoding utf8

# 1) WizTree export (MFT)
$wzcsv = Join-Path $WorkDir "wiztree.csv"
if (Test-Path $wzcsv) { Remove-Item $wzcsv }
$p = Start-Process -FilePath $WZ -ArgumentList @($Root, "/export=$wzcsv", "/admin=1", "/fullpath=1", "/exit") -Wait -PassThru
"WIZTREE_EXIT=$($p.ExitCode)" | Out-File $status -Append -Encoding utf8

# 2) Wiztri scanner MFT -> JSON tree
$wj = Join-Path $WorkDir "wiztri.json"
if (Test-Path $wj) { Remove-Item $wj }
& $Scan $Root | Out-File $wj -Encoding utf8

$okCsv = Test-Path $wzcsv; $okJson = Test-Path $wj
"CSV_EXISTS=$okCsv SIZE=$((Get-Item $wzcsv -ErrorAction SilentlyContinue).Length)" | Out-File $status -Append -Encoding utf8
"JSON_EXISTS=$okJson SIZE=$((Get-Item $wj -ErrorAction SilentlyContinue).Length)" | Out-File $status -Append -Encoding utf8
"DONE" | Out-File $status -Append -Encoding utf8
if ($okCsv -and $okJson) {
  $py = Resolve-Path (Join-Path $here "analyze.py")
  & python -I $py $wzcsv $wj | Out-File (Join-Path $WorkDir "analyze.txt") -Encoding utf8
  Get-Content (Join-Path $WorkDir "analyze.txt")
}
