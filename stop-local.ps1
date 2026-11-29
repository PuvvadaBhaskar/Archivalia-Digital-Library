Set-Location $PSScriptRoot
if(Test-Path logs/pids.txt){Get-Content logs/pids.txt | ForEach-Object { $p=Get-Process -Id ([int]$_) -ErrorAction SilentlyContinue; if($p -and $p.ProcessName -eq 'java'){Stop-Process -Id $p.Id} }; Remove-Item logs/pids.txt}
