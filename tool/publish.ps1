param(
  [string]$Version = "1.0.0",
  [string]$Message = "release: v$Version"
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

& "$PSScriptRoot/finalize_listing.ps1"

git add -A
git commit -m $Message
git push origin main

git tag "v$Version"
git push origin "v$Version"

Write-Host "Tag v$Version pushed. CI builds signed AAB/APK, renders store assets and attaches them to the GitHub Release."
Write-Host "Download app-release.aab + store/icon_512.png + store/feature_1024x500.png from the Release and upload them to RuStore Console with store/ru_listing.md copy."