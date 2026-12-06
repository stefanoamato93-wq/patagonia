# Renders icon-512/192/180.png from favicon.svg with headless Chrome. Run after editing favicon.svg.
$d = Split-Path -Parent $MyInvocation.MyCommand.Path
$chrome = @("C:\Program Files\Google\Chrome\Application\chrome.exe", "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
$s = Join-Path $env:TEMP "patagonia_icons"
New-Item -ItemType Directory -Force $s | Out-Null
$svgUrl = ([Uri](Join-Path $d "favicon.svg")).AbsoluteUri
foreach ($n in 512, 192, 180) {
  $h = Join-Path $s "i$n.html"
  "<html><body style='margin:0'><img src='$svgUrl' width=$n height=$n style='display:block'></body></html>" | Set-Content $h
  $tmp = Join-Path $s "icon-$n.png"
  $a = @("--headless=new", "--disable-gpu", "--hide-scrollbars", "--user-data-dir=$s\prof", "--window-size=$n,$n", "--screenshot=$tmp", ([Uri]$h).AbsoluteUri)
  Start-Process -FilePath $chrome -ArgumentList $a -Wait -WindowStyle Hidden
  Copy-Item $tmp (Join-Path $d "icon-$n.png") -Force
}
Get-ChildItem $d -Filter "icon-*.png" | Select-Object Name, Length
