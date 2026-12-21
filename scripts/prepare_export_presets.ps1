param(
    [string]$VersionName = "0.1.0",
    [int]$VersionCode = 1
)

$ErrorActionPreference = "Stop"

if ($VersionCode -lt 1) {
    throw "VersionCode must be a positive integer (got $VersionCode)."
}

$RootDir = Split-Path -Parent $PSScriptRoot
$TemplateFile = Join-Path $RootDir "game\export_presets.cfg.template"
$OutputFile = Join-Path $RootDir "game\export_presets.cfg"

if (-not (Test-Path $TemplateFile)) {
    throw "Missing template file: $TemplateFile"
}

$CleanSemver = $VersionName.TrimStart('v')
$BaseSemver = ($CleanSemver -split '-')[0]
$Parts = $BaseSemver.Split('.')
if ($Parts.Count -lt 3) {
    throw "VersionName must start with numeric Major.Minor.Patch (got '$VersionName')."
}
$VersionQuad = "{0}.{1}.{2}.{3}" -f $Parts[0], $Parts[1], $Parts[2], $VersionCode

$Content = Get-Content -Path $TemplateFile -Raw
$Content = $Content.Replace("__VERSION_NAME__", $CleanSemver)
$Content = $Content.Replace("__VERSION_CODE__", "$VersionCode")
$Content = $Content.Replace("__VERSION_QUAD__", $VersionQuad)

Set-Content -Path $OutputFile -Value $Content -Encoding UTF8 -NoNewline
Write-Host "Generated $OutputFile (versionName=$CleanSemver, versionCode=$VersionCode, windowsQuad=$VersionQuad)."
