<#
  Prepares docs/ for Netlify: copies game screenshots and writes the gallery manifest.

  Fixes over the previous version:
    - $PSScriptRoot is empty during param() binding in PowerShell 5.1,
      so the repo root is resolved in the script body via $MyInvocation.
    - The script is ASCII-only: PowerShell 5.1 reads .ps1 without BOM as CP1251,
      which corrupted Cyrillic literals. Russian captions now come from the page
      (docs/index.html derives them from file names), so no encoding can break this file.

  Run from the repo root:
    powershell -ExecutionPolicy Bypass -File tool\build_docs.ps1
    git add docs tool/build_docs.ps1
    git commit -m "docs: release page 1.1.0 with screenshot gallery"
    git push

  Netlify: publish directory = docs
  Privacy URL kept alive: https://kuznetsivoin.netlify.app/#privacy
#>
[CmdletBinding()]
param(
    [string]$Root
)

$ErrorActionPreference = 'Stop'

if (-not $Root) {
    $self = $MyInvocation.MyCommand.Path
    if ($self) {
        $Root = Split-Path -Parent (Split-Path -Parent $self)
    } else {
        $Root = (Get-Location).Path
    }
}
$Root = (Resolve-Path -LiteralPath $Root).Path

$srcDir  = Join-Path $Root 'screenshots'
$docsDir = Join-Path $Root 'docs'
$dstDir  = Join-Path $docsDir 'screenshots'

if (-not (Test-Path -LiteralPath $docsDir)) {
    throw "docs directory not found: $docsDir"
}

if (Test-Path -LiteralPath $dstDir) { Remove-Item -LiteralPath $dstDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $dstDir | Out-Null

$files = @()
if (Test-Path -LiteralPath $srcDir) {
    $files = Get-ChildItem -LiteralPath $srcDir -File -Recurse |
             Where-Object { $_.Extension -match '^\.(png|jpg|jpeg|webp)$' } |
             Sort-Object @{ Expression = {
                 $m = [regex]::Match($_.BaseName, '(\d+)')
                 if ($m.Success) { [int]$m.Groups[1].Value } else { 9999 }
             }}, BaseName
} else {
    Write-Warning "screenshots directory not found: $srcDir - gallery will be hidden on the page."
}

$names = New-Object System.Collections.Generic.List[string]
$used  = @{}
$index = 0

foreach ($f in $files) {
    $index++
    $name = $f.Name
    if ($used.ContainsKey($name.ToLower())) {
        $name = ('{0:D2}' -f $index) + '_' + $f.Name
    }
    $used[$name.ToLower()] = $true
    Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $dstDir $name) -Force
    $names.Add($name)
}

$quoted = @()
foreach ($n in $names) {
    $escaped = $n.Replace('\', '\\').Replace('"', '\"')
    $quoted += '"' + $escaped + '"'
}
$json = '[' + ($quoted -join ',') + ']'

$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText((Join-Path $dstDir 'manifest.json'), $json, $utf8NoBom)

$indexHtml = Join-Path $docsDir 'index.html'
if (-not (Test-Path -LiteralPath $indexHtml)) {
    Write-Warning 'docs/index.html is missing - put the release page there before publishing.'
} else {
    $html = [System.IO.File]::ReadAllText($indexHtml)
    if ($html -notmatch 'id="privacy"') {
        Write-Warning 'docs/index.html has no id="privacy" section - the RuStore privacy link would break.'
    }
}

Write-Host ''
Write-Host ("Done: {0} shot(s) -> docs/screenshots" -f $names.Count) -ForegroundColor Green
if ($names.Count -gt 0) {
    $names | ForEach-Object { [PSCustomObject]@{ File = $_ } } | Format-Table -AutoSize
}
Write-Host 'Publish: Netlify, publish directory = docs.' -ForegroundColor DarkGray