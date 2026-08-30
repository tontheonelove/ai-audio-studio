[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$DestinationDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$archiveUrl = 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip'
$checksumUrl = "$archiveUrl.sha256"
$destination = [System.IO.Path]::GetFullPath($DestinationDirectory)
$tempBase = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath())
$tempDirectory = Join-Path $tempBase ('ai-audio-studio-ffmpeg-' + [guid]::NewGuid().ToString('N'))
$archivePath = Join-Path $tempDirectory 'ffmpeg.zip'
$checksumPath = Join-Path $tempDirectory 'ffmpeg.zip.sha256'
$extractPath = Join-Path $tempDirectory 'extracted'

try {
    New-Item -ItemType Directory -Path $tempDirectory | Out-Null
    New-Item -ItemType Directory -Path $extractPath | Out-Null
    New-Item -ItemType Directory -Path $destination -Force | Out-Null

    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -UseBasicParsing -Uri $archiveUrl -OutFile $archivePath
    Invoke-WebRequest -UseBasicParsing -Uri $checksumUrl -OutFile $checksumPath

    $expectedHash = ((Get-Content -LiteralPath $checksumPath -Raw).Trim() -split '\s+')[0].ToUpperInvariant()
    $actualHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($expectedHash -notmatch '^[A-F0-9]{64}$' -or $actualHash -ne $expectedHash) {
        throw 'FFmpeg archive SHA-256 verification failed.'
    }

    Expand-Archive -LiteralPath $archivePath -DestinationPath $extractPath -Force
    $ffmpegSource = Get-ChildItem -LiteralPath $extractPath -Filter 'ffmpeg.exe' -File -Recurse |
        Where-Object { $_.Directory.Name -eq 'bin' } |
        Select-Object -First 1
    if (-not $ffmpegSource) {
        throw 'ffmpeg.exe was not found in the downloaded archive.'
    }

    $ffprobeSource = Join-Path $ffmpegSource.Directory.FullName 'ffprobe.exe'
    if (-not (Test-Path -LiteralPath $ffprobeSource -PathType Leaf)) {
        throw 'ffprobe.exe was not found in the downloaded archive.'
    }

    $ffmpegDestination = Join-Path $destination 'ffmpeg.exe'
    $ffprobeDestination = Join-Path $destination 'ffprobe.exe'
    Copy-Item -LiteralPath $ffmpegSource.FullName -Destination $ffmpegDestination -Force
    Copy-Item -LiteralPath $ffprobeSource -Destination $ffprobeDestination -Force

    & $ffmpegDestination -version *> $null
    if ($LASTEXITCODE -ne 0) {
        throw 'The downloaded ffmpeg.exe failed its version check.'
    }

    Write-Host '[OK] ดาวน์โหลดและติดตั้ง FFmpeg + FFprobe เสร็จ'
}
catch {
    Write-Error "ติดตั้ง FFmpeg ไม่สำเร็จ: $($_.Exception.Message)" -ErrorAction Continue
    exit 1
}
finally {
    $resolvedTemp = [System.IO.Path]::GetFullPath($tempDirectory)
    $safePrefix = $tempBase.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
    if ($resolvedTemp.StartsWith($safePrefix, [System.StringComparison]::OrdinalIgnoreCase) -and
        (Split-Path -Leaf $resolvedTemp).StartsWith('ai-audio-studio-ffmpeg-')) {
        Remove-Item -LiteralPath $resolvedTemp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
