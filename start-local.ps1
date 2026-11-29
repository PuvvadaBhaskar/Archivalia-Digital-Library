$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$mods=@('Eureka-server','auth-service','book-service','fine-service','borrow-service','archi-api-gateway')
$ports=@(8761,8081,8082,8084,8083,8080)
if (-not $env:DB_USERNAME) {$env:DB_USERNAME='root'}
if (-not (Test-Path Env:DB_PASSWORD)) { $env:DB_PASSWORD=Read-Host 'Enter local MySQL password' }
$env:DB_URL='jdbc:mysql://localhost:3306/sosbackend'
New-Item -ItemType Directory -Force logs | Out-Null
for ($i=0;$i -lt $mods.Count;$i++) {
  $m=$mods[$i]; $port=$ports[$i]
  $jar=Get-ChildItem "$m/target/*.jar" | Where-Object {$_.Name -notlike '*original*'} | Select-Object -First 1
  if (-not $jar) {throw "Build first: $m"}
  $p=Start-Process java -ArgumentList @('-jar',('"'+$jar.FullName+'"')) -RedirectStandardOutput "logs/$m.log" -RedirectStandardError "logs/$m.err.log" -PassThru
  Add-Content logs/pids.txt $p.Id
  $ready=$false
  for($j=0;$j -lt 90;$j++){Start-Sleep -Seconds 2; if($p.HasExited){throw "$m exited; inspect logs"}; try {if((Invoke-RestMethod "http://localhost:$port/actuator/health" -TimeoutSec 3).status -eq 'UP'){$ready=$true;break}} catch {} }
  if(-not $ready){throw "$m did not become healthy; inspect logs"}
  Write-Host "$m UP on $port"
}
Write-Host 'Check http://localhost:8761/ and http://localhost:8080/swagger-ui.html'
