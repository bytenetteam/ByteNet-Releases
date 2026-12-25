param(
    [Parameter(Mandatory = $true)]
    [string]$Tag,

    [string]$LiteVersion = "",
    [string]$MobileVersion = "",
    [int]$MobileVersionCode = 0,
    [string]$Notes = "Bug fixes and improvements.",

    [string]$LiteExe = "F:\Apps\ByteNet\ByteNet-PC-Lite\release\ByteNetLite.exe",
    [string]$MobileApk = "F:\Apps\ByteNet\ByteNet-Mobile\ByteNet-Mobile.apk",

    [switch]$Mandatory,
    [switch]$Push
)

$ErrorActionPreference = "Stop"
$RepoBase = "https://github.com/bytenetteam/ByteNet-Releases"
$ManifestPath = Join-Path $PSScriptRoot "updates.json"

if (-not $LiteVersion -and -not $MobileVersion) {
    throw "Provide at least -LiteVersion or -MobileVersion."
}

$manifest = [ordered]@{
    schemaVersion = 1
    updatedAt     = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    lite          = $null
    mobile        = $null
}

if (Test-Path $ManifestPath) {
    $existing = Get-Content $ManifestPath -Raw | ConvertFrom-Json
    if ($existing.lite)   { $manifest.lite   = $existing.lite }
    if ($existing.mobile) { $manifest.mobile = $existing.mobile }
}

$nowIso = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

if ($LiteVersion) {
    if (-not (Test-Path $LiteExe)) { throw "Lite executable not found: $LiteExe" }
    $file = Get-Item $LiteExe
    $hash = (Get-FileHash -Path $LiteExe -Algorithm SHA256).Hash.ToLowerInvariant()
    $manifest.lite = [ordered]@{
        version     = $LiteVersion.TrimStart("v", "V")
        url         = "$RepoBase/releases/download/$Tag/ByteNetLite.exe"
        sha256      = $hash
        size        = [int64]$file.Length
        notes       = $Notes
        publishedAt = $nowIso
        releaseUrl  = "$RepoBase/releases/tag/$Tag"
        mandatory   = [bool]$Mandatory
    }
    Write-Host "Lite $($manifest.lite.version): $($file.Length) bytes | sha256=$hash" -ForegroundColor Cyan
}

if ($MobileVersion) {
    if (-not (Test-Path $MobileApk)) { throw "Mobile APK not found: $MobileApk" }
    $file = Get-Item $MobileApk
    $hash = (Get-FileHash -Path $MobileApk -Algorithm SHA256).Hash.ToLowerInvariant()
    $vc = $MobileVersionCode
    if ($vc -le 0) {
        if ($manifest.mobile -and $manifest.mobile.versionCode) {
            $vc = [int]$manifest.mobile.versionCode + 1
        } else {
            $vc = 1
        }
    }
    $manifest.mobile = [ordered]@{
        version     = $MobileVersion.TrimStart("v", "V")
        versionCode = $vc
        url         = "$RepoBase/releases/download/$Tag/ByteNet-Mobile.apk"
        sha256      = $hash
        size        = [int64]$file.Length
        notes       = $Notes
        publishedAt = $nowIso
        releaseUrl  = "$RepoBase/releases/tag/$Tag"
        mandatory   = [bool]$Mandatory
    }
    Write-Host "Mobile $($manifest.mobile.version) (code $vc): $($file.Length) bytes | sha256=$hash" -ForegroundColor Cyan
}

$json = $manifest | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText($ManifestPath, "$json`n", (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Updated $ManifestPath" -ForegroundColor Green

if ($Push) {
    Push-Location $PSScriptRoot
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        git add updates.json README.md publish-release.ps1
        if ($LASTEXITCODE -ne 0) { throw "git add failed" }
        git commit -m "Release $Tag"
        if ($LASTEXITCODE -ne 0) { throw "git commit failed" }
        git push -u origin main
        if ($LASTEXITCODE -ne 0) { throw "git push failed" }
    } finally {
        $ErrorActionPreference = $prevEap
        Pop-Location
    }
}

Write-Host ""
Write-Host "Next step: upload the built file(s) to GitHub Release tag '$Tag':" -ForegroundColor Yellow
Write-Host "  $RepoBase/releases/new?tag=$Tag"
