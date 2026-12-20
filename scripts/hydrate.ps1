param(
    [Parameter(Mandatory=$true)][string]$ProjectName,
    [string]$Engine = "Godot 4",
    [string]$TargetPlatform = "Desktop"
)

$slug = ($ProjectName.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
$manifest = Get-Content "template.manifest.json" -Raw | ConvertFrom-Json
$manifest.project.name = $ProjectName
$manifest.project.slug = $slug
$manifest.project.engine = $Engine
$manifest.project.targetPlatform = $TargetPlatform
$manifest.bootstrap.status = "complete"
$manifest | ConvertTo-Json -Depth 10 | Set-Content "template.manifest.json" -Encoding UTF8

Write-Host "Hydrated template.manifest.json for '$ProjectName' ($slug) using $Engine."
