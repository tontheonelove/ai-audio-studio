[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$DestinationDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$releaseBaseUrl = 'https://nodejs.org/dist/latest-v24.x'
$destination = [System.IO.Path]::GetFullPath($DestinationDirectory)
$destinationParent = Split-Path -Parent $destination
$tempBase = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath())
$tempDirectory = Join-Path $tempBase ('ai-audio-studio-node-' + [guid]::NewGuid().ToString('N'))
$checksumsPath = Join-Path $tempDirectory 'SHASUMS256.txt'
$extractPath = Join-Path $tempDirectory 'extracted'

try {
    if ((Split-Path -Leaf $destination) -ne 'node' -or (Split-Path -Leaf $destinationParent) -ne '.runtime') {
        throw 'Node.js destination must be the project .runtime\node directory.'
    }

    New-Item -ItemType Directory -Path $tempDirectory | Out-Null
    New-Item -ItemType Directory -Path $extractPath | Out-Null

    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -UseBasicParsing -Uri "$releaseBaseUrl/SHASUMS256.txt" -OutFile $checksumsPath
    $checksums = Get-Content -LiteralPath $checksumsPath -Raw
    $archiveMatch = [regex]::Match(
        $checksums,
        '(?m)^(?<hash>[A-Fa-f0-9]{64})\s+(?<file>node-v[0-9.]+-win-x64\.zip)\r?$'
    )
    if (-not $archiveMatch.Success) {
        throw 'The Node.js Windows x64 archive was not listed in SHASUMS256.txt.'
    }

    $expectedHash = $archiveMatch.Groups['hash'].Value.ToUpperInvariant()
    $archiveName = $archiveMatch.Groups['file'].Value
    $archivePath = Join-Path $tempDirectory $archiveName
    Invoke-WebRequest -UseBasicParsing -Uri "$releaseBaseUrl/$archiveName" -OutFile $archivePath

    $actualHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($actualHash -ne $expectedHash) {
        throw 'Node.js archive SHA-256 verification failed.'
    }

    Expand-Archive -LiteralPath $archivePath -DestinationPath $extractPath -Force
    $nodeSource = Get-ChildItem -LiteralPath $extractPath -Filter 'node.exe' -File -Recurse |
        Select-Object -First 1
    if (-not $nodeSource) {
        throw 'node.exe was not found in the downloaded archive.'
    }

    $runtimeSource = $nodeSource.Directory.FullName
    if (-not (Test-Path -LiteralPath (Join-Path $runtimeSource 'npm.cmd') -PathType Leaf)) {
        throw 'npm.cmd was not found in the downloaded archive.'
    }

    New-Item -ItemType Directory -Path $destinationParent -Force | Out-Null
    if (Test-Path -LiteralPath $destination) {
        Remove-Item -LiteralPath $destination -Recurse -Force
    }
    Copy-Item -LiteralPath $runtimeSource -Destination $destination -Recurse

    $nodeDestination = Join-Path $destination 'node.exe'
    $npmDestination = Join-Path $destination 'npm.cmd'
    & $nodeDestination -e "const major = Number(process.versions.node.split('.')[0]); process.exit(major === 24 ? 0 : 1)"
    if ($LASTEXITCODE -ne 0) {
        throw 'The downloaded Node.js runtime failed its version check.'
    }
    & $npmDestination --version *> $null
    if ($LASTEXITCODE -ne 0) {
        throw 'The downloaded npm failed its version check.'
    }

    Write-Host '[OK] ดาวน์โหลดและติดตั้ง Node.js 24 LTS + npm เสร็จ'
}
catch {
    Write-Error "ติดตั้ง Node.js ไม่สำเร็จ: $($_.Exception.Message)" -ErrorAction Continue
    exit 1
}
finally {
    $resolvedTemp = [System.IO.Path]::GetFullPath($tempDirectory)
    $safePrefix = $tempBase.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
    if ($resolvedTemp.StartsWith($safePrefix, [System.StringComparison]::OrdinalIgnoreCase) -and
        (Split-Path -Leaf $resolvedTemp).StartsWith('ai-audio-studio-node-')) {
        Remove-Item -LiteralPath $resolvedTemp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
