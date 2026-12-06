# SPDX-License-Identifier: GPL-3.0-or-later
param(
    [ValidateSet(0,1024,2048)]
    [int]$MB = 0,
    [switch]$Plan,
    [switch]$Check
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'paths.ps1')
$root = Split-Path -Parent $PSScriptRoot
$runtime = Join-Path $root 'bin\larp.exe'
if ((Get-LarpVendor $runtime) -ne 'Nvidia') {
    throw 'Execute configurar-larp.cmd com o pacote NVIDIA antes de ajustar o perfil do driver.'
}

if ($MB -eq 0 -and -not $Check) {
    $smi = Get-Command nvidia-smi.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $smi) { throw 'nvidia-smi nao encontrado. Use o CMD de 1024 ou 2048 MiB conforme a sua VRAM.' }
    $report = & $smi.Source '--query-gpu=memory.total' '--format=csv,noheader,nounits'
    if ($LASTEXITCODE -ne 0) { throw 'O driver NVIDIA nao conseguiu ler a VRAM. Use um dos CMDs manuais.' }
    $memory = @($report | ForEach-Object { if ($_ -match '^\s*(\d+)\s*$') { [int]$Matches[1] } })
    if (-not $memory.Count -or $memory.Count -ne @($report).Count) {
        throw 'VRAM da NVIDIA indisponivel. Use o CMD de 1024 ou 2048 MiB conforme a sua placa.'
    }
    $smallest = ($memory | Measure-Object -Minimum).Minimum
    # Leave room for driver-reported reservations on cards sold as 12 GiB.
    $MB = if ($smallest -ge 11776) { 2048 } else { 1024 }
    Write-Host "VRAM NVIDIA detectada: $($memory -join ', ') MiB. Heap escolhido: $MB MiB."
}

$extraExe = 'game_scarlett_master.exe'
$readArgs = @('nv-profile', '--lang', 'en', '--exe', $extraExe)
if ($Plan -and -not $Check) {
    Write-Output ('"{0}" {1} --mb {2}' -f $runtime, ($readArgs -join ' '), $MB)
    return
}

$current = & $runtime @readArgs
if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel ler o perfil NVIDIA.' }
$current | Write-Output
if ($Check) { return }
$expected = 'shader heap {0} MiB \(' -f $MB
if (@($current | Where-Object { $_ -match $expected }).Count -eq 2) {
    Write-Host 'Os dois executaveis ja usam o heap selecionado.'
    return
}
if (Get-Process -Name 'larp' -ErrorAction SilentlyContinue) {
    throw 'Feche o LARP antes de alterar o perfil NVIDIA.'
}

Write-Host "Aplicando $MB MiB ao larp.exe e ao executavel do jogo. Confirme o aviso do Windows."
$writeArgs = $readArgs + @('--mb', [string]$MB)
$process = Start-Process -FilePath $runtime -ArgumentList $writeArgs -Verb RunAs -WindowStyle Hidden -Wait -PassThru
if ($process.ExitCode -ne 0) { throw "O LARP retornou $($process.ExitCode) ao gravar o perfil." }
$verified = & $runtime @readArgs
$verified | Write-Output
if ($LASTEXITCODE -ne 0 -or @($verified | Where-Object { $_ -match $expected }).Count -ne 2) {
    throw 'O driver nao confirmou o valor selecionado nos dois executaveis.'
}
Write-Host 'Perfil NVIDIA verificado.'
