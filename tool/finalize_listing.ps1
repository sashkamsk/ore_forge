$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

$remote = git remote get-url origin
if ($remote -match 'github\.com[:/](?<owner>[^/]+)/(?<repo>[^/.]+)') {
  $owner = $Matches.owner
  $repo = $Matches.repo
  $pagesUrl = "https://$owner.github.io/$repo/"
  $listing = Get-Content store/ru_listing.md -Raw -Encoding UTF8
  $listing = $listing -replace 'https://[A-Za-z0-9-]+\.github\.io/[^\s/]+/', $pagesUrl
  Set-Content store/ru_listing.md -Value $listing -Encoding UTF8 -NoNewline
  Write-Host "Privacy URL set to $pagesUrl#privacy"
} else {
  throw "Cannot parse GitHub owner/repo from remote: $remote"
}