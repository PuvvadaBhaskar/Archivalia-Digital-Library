@echo off
cd /d "%~dp0"
call archi-api-gateway\mvnw.cmd -f pom.xml clean verify
if errorlevel 1 exit /b 1
