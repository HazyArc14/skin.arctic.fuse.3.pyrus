<#
Copies the skin into a Kodi addons folder for testing.
Textures.xbt is skipped so Kodi reads the loose PNGs in media/, which lets edited artwork show up without repacking.

  .\deploy.ps1 -Target "$env:APPDATA\Kodi\addons"
  .\deploy.ps1 -Target "\\coreelec\Kodi\addons"
#>
param(
    [Parameter(Mandatory = $true)][string]$Target
)

$ErrorActionPreference = 'Stop'
$source = $PSScriptRoot
$id = ([xml](Get-Content -Raw (Join-Path $source 'addon.xml'))).addon.id
$dest = Join-Path $Target $id

if (-not (Test-Path $Target)) { throw "Addons folder not found: $Target" }

# /MIR also removes a Textures.xbt left behind by an earlier full copy.
robocopy $source $dest /MIR /NFL /NDL /NJH /NJS /NP `
    /XD .git .github `
    /XF Textures.xbt deploy.ps1 .gitignore .gitattributes
if ($LASTEXITCODE -ge 8) { throw "robocopy failed with exit code $LASTEXITCODE" }

Write-Host "Deployed $id to $dest. Reload the skin in Kodi (or restart it) to see changes."
exit 0
