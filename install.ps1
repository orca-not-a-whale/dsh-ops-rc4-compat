# dsh-ops-rc4-compat · install dsh-ops 0.5.9 from the GitHub Release
# 用法: powershell -ExecutionPolicy Bypass -File .\install.ps1 [-Profile desktop] [-Mirror https://gh-proxy.com/] [-DryRun] [-File <tgz>]
param(
  [string]$Profile = "desktop",
  [string]$DshCli = "",
  [string]$Mirror = "",
  [string]$File = "",
  [switch]$DryRun
)
$ErrorActionPreference = "Stop"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$ProgressPreference = "SilentlyContinue"

$Version = "0.5.9"
$Sha = "19c8c13585387edc26cfa45d905d8e173210024ed8b9a8a7f4e1752ccd83e7cb"
$Url = "https://github.com/T-Auto/dsh-ops/releases/download/v$Version/dsh-ops-$Version.tgz"

# 1) 找 DSH 自带 CLI
if (-not $DshCli) {
  $cand = Join-Path $env:LOCALAPPDATA "Programs\DeepSeek Harness\resources\runtime\cli\bin\dsh.cmd"
  if (Test-Path $cand) { $DshCli = $cand }
  else {
    $c = Get-Command dsh -ErrorAction SilentlyContinue
    if ($c) { $DshCli = $c.Source }
  }
}
if (-not $DshCli -or -not (Test-Path $DshCli)) {
  throw "找不到 DSH 的 CLI。请用 -DshCli 指定 dsh.cmd 的路径。"
}
$cliVer = (& $DshCli --version 2>&1 | Out-String).Trim()
Write-Host "DSH CLI    : $DshCli"
Write-Host "DSH version: $cliVer"
if ($cliVer -notmatch '^0\.3\.0-rc\.[34]') {
  Write-Warning "本脚本针对 DSH 0.3.0-rc.4（rc.3 也可）。当前是 $cliVer，也可以试，出问题就用官方渠道。"
}

# 2) 下载（或使用本地文件）
$vendor = Join-Path $env:USERPROFILE ".dsh\dsh-ops-vendor"
New-Item -ItemType Directory -Path $vendor -Force | Out-Null
$tgz = Join-Path $vendor "dsh-ops-$Version.tgz"
if ($File) {
  Copy-Item -LiteralPath $File -Destination $tgz -Force
  Write-Host "使用本地文件: $File"
} elseif (Test-Path $tgz) {
  Write-Host "已有缓存: $tgz"
} else {
  $dl = if ($Mirror) { $Mirror.TrimEnd('/') + "/" + $Url } else { $Url }
  Write-Host "下载: $dl"
  & curl.exe -fL --retry 3 --retry-delay 2 --connect-timeout 20 --max-time 600 -o $tgz $dl
  if ($LASTEXITCODE -ne 0) {
    throw "下载失败。可以加 -Mirror https://gh-proxy.com/ ，或手动下载后用 -File <tgz路径>"
  }
}

# 3) SHA256 校验
$h = (Get-FileHash -LiteralPath $tgz -Algorithm SHA256).Hash.ToLower()
if ($h -ne $Sha) {
  Remove-Item -LiteralPath $tgz -Force -ErrorAction SilentlyContinue
  throw "SHA256 不匹配！`n  得到: $h`n  期望: $Sha`n（坏文件已删，重跑会重新下载）"
}
Write-Host "SHA256 ✓ $h"

if ($DryRun) {
  Write-Host "DryRun: 未安装。tarball 在 $tgz"
  exit 0
}

# 4) 先卸旧版（如果有），再装本地 tarball
Write-Host "`n[1/2] 卸掉旧版 dsh-ops（如果装过）..."
& $DshCli plugin --profile $Profile remove dsh-ops 2>&1 | Out-Null
Write-Host "[2/2] 安装 dsh-ops@$Version（本地 tarball）..."
& $DshCli plugin --profile $Profile add $tgz
if ($LASTEXITCODE -ne 0) { throw "dsh plugin add 失败（exit $LASTEXITCODE）" }

Write-Host "`n--- dsh plugin why dsh-ops ---"
& $DshCli plugin --profile $Profile why dsh-ops

Write-Host "`n完成。重启 DeepSeek Harness 让插件生效。"
Write-Host "若没生效，跑一下：`"$DshCli`" plugin --profile $Profile why dsh-ops"
