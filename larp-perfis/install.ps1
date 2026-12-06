# SPDX-License-Identifier: GPL-3.0-or-later
param(
    [ValidateSet('Nvidia','AMD')]
    [string]$Vendor,
    [string]$GameDir,
    [string]$Archive
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'paths.ps1')
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'bin'
$title = Find-GameExecutable -Root $root -GameDir $GameDir
if (-not $title -and -not $GameDir) {
    $folder = Read-Host 'Caminho da pasta do jogo ou do executavel'
    $title = Find-GameExecutable -Root $root -GameDir $folder
}
if (-not $title) { throw 'Executavel do jogo ausente. Informe a pasta correta com -GameDir.' }

if (Test-Path -LiteralPath $bin) {
    $installed = Get-LarpVendor (Join-Path $bin 'larp.exe')
    if (-not $installed) { throw 'Ja existe uma pasta bin sem o LARP v1.1.6 reconhecido. Use uma nova pasta para o pacote.' }
    if ($Vendor -and $Vendor -ne $installed) { throw "Este LARP ja esta instalado para $installed. Para outra GPU, use uma nova pasta." }
    Write-Host "LARP v1.1.6 encontrado ($installed)."
} else {
    if (-not $Vendor) {
        $selection = Read-Host 'GPU dedicada (Nvidia ou AMD)'
        if ($selection -notin 'Nvidia','AMD') { throw 'Escolha Nvidia ou AMD e execute novamente.' }
        $Vendor = $selection
    }
    $release = $script:RuntimeReleases[$Vendor]
    $staging = Join-Path $root ('.larp-install-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $staging | Out-Null
    try {
        if ($Archive) {
            $zip = (Get-Item -LiteralPath $Archive).FullName
        } else {
            $zip = Join-Path $staging $release.Archive
            $url = 'https://github.com/gamingwithhomie/larp/releases/download/{0}/{1}' -f $release.Tag, $release.Archive
            Write-Host "Baixando $($release.Archive) do projeto LARP..."
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip
        }
        if ((Get-Sha256 $zip) -ne $release.ArchiveHash) {
            throw 'O SHA-256 do ZIP difere do publicado pelo projeto LARP.'
        }

        $expanded = Join-Path $staging 'expanded'
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $expanded)
        $runtimes = @(Get-ChildItem -LiteralPath $expanded -Filter 'larp.exe' -File -Recurse |
            Where-Object { $_.Directory.Name -eq 'bin' })
        if ($runtimes.Count -ne 1 -or (Get-LarpVendor $runtimes[0].FullName) -ne $Vendor) {
            throw 'Estrutura ou executavel inesperado no ZIP do LARP.'
        }
        $sourceBin = $runtimes[0].Directory.FullName
        if (-not $sourceBin.StartsWith($expanded + '\', [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Pasta do executavel fora do diretorio de instalacao temporario.'
        }
        [IO.Directory]::Move($sourceBin, $bin)
        Write-Host "LARP v1.1.6 instalado ($Vendor)."
    } finally {
        $resolved = (Resolve-Path -LiteralPath $staging).Path
        if ($resolved -eq $staging -and (Split-Path -Parent $resolved) -eq $root) {
            Remove-Item -LiteralPath $resolved -Recurse -Force
        }
    }
}

Set-Content -LiteralPath (Join-Path $root 'game-dir.txt') -Value (Split-Path -Parent $title) -Encoding UTF8
Write-Host 'Configurado. Abra um CMD series-s-* para escolher o perfil.'
