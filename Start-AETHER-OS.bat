@echo off
cd /d "%~dp0"
where python >NUL 2>&1
if errorlevel 1 (
  echo Python 3.8+ is required. Install Python and run this file again.
  echo You can also open index.html directly to preview the UI.
  pause
  exit /b 1
)
set "PFILE=%TEMP%\aether-bridge-port.txt"
if exist "%PFILE%" del /q "%PFILE%"
call :probe 2
if not exist "%PFILE%" goto startbridge
set /p APORT=<"%PFILE%"
echo AETHER OS bridge is already running at http://127.0.0.1:%APORT%/ -- opening it.
start "" "http://127.0.0.1:%APORT%/"
exit /b 0

:startbridge
echo Starting AETHER OS local bridge...
echo Windows provides the static UI; real Linux commands require Termux or iSH.
start "AETHER OS Bridge" cmd /k "python bridge\server.py"
call :probe 15
set "APORT=8787"
if exist "%PFILE%" set /p APORT=<"%PFILE%"
echo Opening http://127.0.0.1:%APORT%/ (the bridge moves to the next free port when 8787 is busy).
start "" "http://127.0.0.1:%APORT%/"
exit /b 0

:probe
if exist "%PFILE%" del /q "%PFILE%"
powershell -NoProfile -Command "for($i=0;$i -lt %~1;$i++){$cs=@();for($p=8787;$p -le 8807;$p++){$c=New-Object System.Net.Sockets.TcpClient;$t=$c.ConnectAsync('127.0.0.1',$p);$cs+=[pscustomobject]@{p=$p;c=$c;t=$t}};[void][System.Threading.Tasks.Task]::WaitAll(@($cs | ForEach-Object {$_.t}),500);foreach($x in $cs){if($x.t.IsCompleted -and -not $x.t.IsFaulted -and -not $x.t.IsCanceled){try{if($x.c.Connected){$r=Invoke-WebRequest -UseBasicParsing -TimeoutSec 1 ('http://127.0.0.1:{0}/api/health' -f $x.p);if($r.Content -match 'bridge.*aether'){$x.c.Close();Set-Content -LiteralPath '%PFILE%' -Encoding ASCII -Value $x.p;exit 0}}}catch{}};$x.c.Close()};Start-Sleep -Milliseconds 500};exit 1"
exit /b 0
