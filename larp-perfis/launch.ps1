# SPDX-License-Identifier: GPL-3.0-or-later
param(
    [Parameter(Mandatory)]
    [string]$Profile,
    [switch]$Plan,
    [switch]$Check,
    [switch]$BindOnly
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'paths.ps1')
$root = Split-Path -Parent $PSScriptRoot
$profiles = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'profiles.json') -Raw | ConvertFrom-Json
$entry = $profiles.PSObject.Properties[$Profile]
if (-not $entry) { throw "Perfil desconhecido: $Profile" }
$choice = $entry.Value
$multiplier = if ($choice.FrameGen -eq 'off') { 1 } elseif ($choice.FrameMultiplier) { [int]$choice.FrameMultiplier } else { 2 }
$bin = Join-Path $root 'bin'
$runtime = Join-Path $bin 'larp.exe'
$title = Find-GameExecutable -Root $root
if (-not ($Plan -or $Check -or $BindOnly) -and (-not $title -or -not (Test-Path -LiteralPath $bin))) {
    & (Join-Path $PSScriptRoot 'install.ps1')
    $title = Find-GameExecutable -Root $root
}
$log = Join-Path $root "logs\larp-perfis\$Profile.log"
if ($BindOnly) { $log = Join-Path $root "logs\larp-perfis\$Profile-bind.log" }

$settings = [ordered]@{
    LARP_GAME_DIR = if ($title) { Split-Path -Parent $title } else { $null }
    LARP_DATA_DIR = Join-Path $root 'data'
    LARP_CACHE_DIR = Join-Path $root 'cache'
    LARP_SHADER_REPLACE = Join-Path $bin 'shader-replace'
    LARP_DLSS_PATH = Join-Path $bin 'dlss'
    LARP_FSR_PATH = Join-Path $bin 'fsr'
    LARP_DSTORAGE_CACHE_GB = '1'
    LARP_FRAME_RATE = '30'
    LARP_LOG = 'info'
    LARP_UPSCALER = $choice.Upscaler
    LARP_UPSCALER_SCALE = $choice.Scale
    LARP_DLSS_PRESET = if ($choice.Upscaler -eq 'dlss') { 'K' } else { $null }
    LARP_SHARPENING = $choice.Sharpness
    LARP_TEXTURE_DETAIL = $choice.Texture
    LARP_FRAME_GENERATION = if ($multiplier -eq 1) { 'off' } else { "${multiplier}x" }
    LARP_FRAME_GENERATOR = if ($choice.FrameGen -eq 'off') { $null } else { $choice.FrameGen }
    LARP_REFLEX = if ($choice.Upscaler -eq 'dlss') { 'on' } else { $null }
    LARP_PIPELINE_WAIT_MS = if ($choice.PipelineWait) { [string]$choice.PipelineWait } else { $null }
    LARP_PERF_OVERLAY = '1'
    LARP_DS_TRIGGERS = '1'
    LARP_PROMPTS = 'auto'
    LARP_TRAINER = '1'
}

if ($Plan) {
    [ordered]@{ Profile = $choice.Name; Executable = $runtime; Console = 'series-s'; StreamBudgetMB = $choice.StreamBudget; Log = $log } + $settings
    return
}

if (-not $title) { throw 'Jogo ausente. Execute configurar-larp.cmd e aponte para a pasta correta.' }
$vendor = Get-LarpVendor $runtime
if (-not $vendor) { throw 'LARP v1.1.6 ausente ou diferente do publicado. Execute configurar-larp.cmd.' }
if ($vendor -eq 'AMD' -and $choice.Upscaler -eq 'dlss') { throw 'Este perfil pede DLSS. Escolha um CMD FSR ou Render Original com o LARP AMD.' }
$required = @($settings.LARP_SHADER_REPLACE, (Join-Path $bin 'D3D12\D3D12Core.dll'))
if ($choice.Upscaler -eq 'dlss') { $required += Join-Path $settings.LARP_DLSS_PATH 'nvngx_dlss.dll' }
if ($choice.FrameGen -eq 'dlss') { $required += Join-Path $settings.LARP_DLSS_PATH 'nvngx_dlssg.dll' }
if ($choice.Upscaler -eq 'fsr' -or $choice.FrameGen -eq 'fsr') {
    $required += Join-Path $settings.LARP_FSR_PATH 'amd_fidelityfx_loader_dx12.dll'
}
if ($choice.Upscaler -eq 'fsr') { $required += Join-Path $settings.LARP_FSR_PATH 'amd_fidelityfx_upscaler_dx12.dll' }
if ($choice.FrameGen -eq 'fsr') { $required += Join-Path $settings.LARP_FSR_PATH 'amd_fidelityfx_framegeneration_dx12.dll' }
foreach ($path in $required) {
    if (-not (Test-Path -LiteralPath $path)) { throw "Arquivo ou pasta ausente: $path. Use o ZIP FULL do LARP." }
}
Write-Host "Series S | $($choice.Name) | LARP v1.1.6 ($vendor)"
if ($choice.FrameGen -eq 'dlss' -and $multiplier -gt 2) {
    Write-Warning 'DLSS MFG requer GPU compativel. Confira o multiplicador efetivo em F10 ou no log do LARP.'
}
if ($Check) { Write-Host 'Dependencias e caminho do jogo verificados.'; return }
if (Get-Process -Name larp -ErrorAction SilentlyContinue) { throw 'Feche a outra sessao do LARP antes de abrir este perfil.' }

Get-ChildItem Env:LARP_* | ForEach-Object { Remove-Item -LiteralPath "Env:$($_.Name)" }
foreach ($setting in $settings.GetEnumerator()) {
    [Environment]::SetEnvironmentVariable($setting.Key, $setting.Value, 'Process')
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $log) | Out-Null
$arguments = @('run', ('"{0}"' -f $title), '--console', 'series-s')
if ($choice.StreamBudget) { $arguments += @('--stream-budget', [string]$choice.StreamBudget) }
if (-not $BindOnly) { $arguments += @('--execute', '--', '-skipToIIS') }
Write-Host "Log: $log"
$errorLog = "$log.err"
$process = Start-Process -FilePath $runtime -ArgumentList $arguments -WorkingDirectory $root `
    -NoNewWindow -PassThru -RedirectStandardOutput $log -RedirectStandardError $errorLog
$null = $process.Handle
$process.WaitForExit()
Get-Content -LiteralPath $errorLog | Add-Content -LiteralPath $log
Remove-Item -LiteralPath $errorLog
exit $process.ExitCode
