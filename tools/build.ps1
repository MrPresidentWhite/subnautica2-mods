# Builds the release zip: dist\SN2-Harp-WaterFilter.zip
$root = Split-Path -Parent $PSScriptRoot
$out  = Join-Path $root 'dist\SN2-Harp-WaterFilter.zip'
New-Item (Split-Path $out) -ItemType Directory -Force | Out-Null
$files = @(Get-ChildItem (Join-Path $root 'package') | ForEach-Object FullName) +
         @('README.md', 'README.de.md', 'LICENSE' | ForEach-Object { Join-Path $root $_ })
Compress-Archive -Path $files -DestinationPath $out -Force
Write-Host "Built $out"
