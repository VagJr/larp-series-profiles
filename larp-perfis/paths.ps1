# SPDX-License-Identifier: GPL-3.0-or-later
$script:RuntimeReleases = @{
    Nvidia = @{
        Tag = 'v1.1.6'
        Archive = 'larp-v1.1.6-windows-nvidia-FULL.zip'
        ArchiveHash = '05085673FA30BB66BE41A47A4C8BC010A8966E5FF83D64BDAE4064233A4FFB20'
        ExeHash = 'AC64BEA2F372CD341448E34CF246C9B3773B736FE71B84EDC25BDBB9A5673D12'
    }
    AMD = @{
        Tag = 'v1.1.6-amd'
        Archive = 'larp-v1.1.6-windows-amd-FULL.zip'
        ArchiveHash = '2538CA2B16A6C05194673CF915A10F6F984D8CD92C17EC0FBB44C0CA30AAB044'
        ExeHash = 'F14B3B357F84E8670B5CB43C6A49C3EA9B8C59F17BCAB3C68427CB69B028AE11'
    }
}

function Find-GameExecutable([string]$Root, [string]$GameDir) {
    $fileName = 'game_scarlett_master.exe'
    $config = Join-Path $Root 'game-dir.txt'
    if (-not $GameDir -and (Test-Path -LiteralPath $config -PathType Leaf)) {
        $GameDir = Get-Content -LiteralPath $config -Encoding UTF8 -TotalCount 1
    }
    if (-not $GameDir) { $GameDir = $Root }
    $path = $GameDir.Trim().Trim('"')
    if (-not $path) { return }
    if (-not [IO.Path]::IsPathRooted($path)) { $path = Join-Path $Root $path }
    if (Test-Path -LiteralPath $path -PathType Container) { $path = Join-Path $path $fileName }
    if ((Split-Path -Leaf $path) -ieq $fileName -and (Test-Path -LiteralPath $path -PathType Leaf)) {
        (Resolve-Path -LiteralPath $path).Path
    }
}

function Get-LarpVendor([string]$Executable) {
    if (-not (Test-Path -LiteralPath $Executable -PathType Leaf)) { return }
    $hash = Get-Sha256 $Executable
    foreach ($name in $script:RuntimeReleases.Keys) {
        if ($script:RuntimeReleases[$name].ExeHash -eq $hash) { return $name }
    }
}

function Get-Sha256([string]$Path) {
    $file = [IO.File]::OpenRead($Path)
    $hasher = [Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($hasher.ComputeHash($file)).Replace('-', '') }
    finally { $hasher.Dispose(); $file.Dispose() }
}
