# One-time: create GitHub repo stefanoamato93-wq/patagonia, push main, enable Pages.
$ErrorActionPreference = "Continue"
$d = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = "patagonia"
$cred = "protocol=https`nhost=github.com`n`n" | git credential fill
$tok = (($cred | Where-Object { $_ -like "password=*" }) -replace "^password=", "")
$usr = (($cred | Where-Object { $_ -like "username=*" }) -replace "^username=", "")
$hdr = @{ Authorization = "token $tok"; "User-Agent" = "kiro"; Accept = "application/vnd.github+json" }

try {
  Invoke-RestMethod -Method Get -Uri "https://api.github.com/repos/$usr/$repo" -Headers $hdr | Out-Null
  "repo exists"
} catch {
  $body = @{ name = $repo; description = "Patagonia trip 2026-27"; private = $false } | ConvertTo-Json
  Invoke-RestMethod -Method Post -Uri "https://api.github.com/user/repos" -Headers $hdr -Body $body -ContentType "application/json" | Out-Null
  "repo created"
}

function G([string[]]$a) {
  for ($i = 1; $i -le 8; $i++) {
    $lk = Join-Path $d ".git\index.lock"
    if (Test-Path $lk) { Remove-Item $lk -Force -ErrorAction SilentlyContinue }
    $out = & git -c safe.directory=* -C $d @a 2>&1
    if ($LASTEXITCODE -eq 0) { return $out }
    if ("$out" -match "Permission denied|index.lock|cannot lock|Unable to create|File exists") { Start-Sleep 3; continue }
    "GIT FAIL: $($a -join ' '): $out"; return
  }
}

if (-not (Test-Path (Join-Path $d ".git"))) { G @("init", "-b", "main") }
G @("add", "index.html", "README.md", "favicon.svg", "manifest.webmanifest", "icon-180.png", "icon-192.png", "icon-512.png", "_render_icons.ps1", "_publish_new_repo.ps1")
G @("commit", "-m", "Patagonia trip site v1")
$remotes = & git -c safe.directory=* -C $d remote
if ($remotes -notcontains "origin") { G @("remote", "add", "origin", "https://github.com/$usr/$repo.git") }
G @("push", "-u", "origin", "main")

try {
  $pb = @{ source = @{ branch = "main"; path = "/" } } | ConvertTo-Json
  Invoke-RestMethod -Method Post -Uri "https://api.github.com/repos/$usr/$repo/pages" -Headers $hdr -Body $pb -ContentType "application/json" | Out-Null
  "pages enabled"
} catch { "pages: " + $_.Exception.Message }

"local HEAD:  " + (& git -c safe.directory=* -C $d rev-parse HEAD)
"remote main: " + (& git -c safe.directory=* -C $d ls-remote origin main)
