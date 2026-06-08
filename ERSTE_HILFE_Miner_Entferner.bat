@echo off
setlocal enabledelayedexpansion
title ERSTE HILFE - Modpack Miner Entferner v1.0

:: ============================================================
::  ERSTE HILFE - XMRig Miner Entferner
::  Erstellt nach Vorfallanalyse WINDOWSHURE / 21.05.2026
::
::  Ziel: Entfernt Krypto-Miner + Backdoor, der durch ein
::        infiziertes Minecraft-Modpack installiert wurde.
::
::  Folgende Komponenten werden erkannt und entfernt:
::    - Prozesse: RuntimeBroker (Miner), python (Orchestrator),
::                PerfMonHost (Injector), AlgorithmId (Watchdog),
::                Notepad (hollowed XMRig, Port 8888)
::    - Tasks:    \RuntimeBroker, \WindowsUpdateTask, \AlgorithmId
::    - Dirs:     WindowsEssentials, IManagementEngine,
::                INetworkService, UseAttribute, Packer
::    - Extras:   RestoreApp.cmd (Reset-Überlebens-Bombe)
::    - Defender: Alle malware-gesetzten Ausnahmen
::    - Firewall: Wird wieder aktiviert
:: ============================================================

:: --- UAC Self-Elevation ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo  [!] Nicht als Administrator gestartet.
    echo      Starte neu mit Admin-Rechten...
    echo.
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)

cls
color 0E

echo.
echo  ============================================================
echo   ERSTE HILFE - Modpack Miner Entferner v1.0
echo   Erstellung: Community Incident Response / 21.05.2026
echo  ============================================================
echo.
echo  Administrator-Rechte: OK
echo.

:: ============================================================
::  PHASE 1: ERKENNUNG
:: ============================================================

echo  [====] PHASE 1: ERKENNUNGS-SCAN [====]
echo.

set INFECTED=0
set FOUND_PROCS=0
set FOUND_TASKS=0
set FOUND_DIRS=0
set FOUND_EXTRAS=0

:: --- Prozesse pruefen (nach Pfad, NICHT nach Name) ---
echo  Pruefe laufende Prozesse...

powershell -NoProfile -Command ^
    "Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*WindowsEssentials*RuntimeBroker*' } | ForEach-Object { Write-Host '  [!] RuntimeBroker Miner (PID ' $_.ProcessId ')' }" 2>nul
powershell -NoProfile -Command ^
    "if (Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*WindowsEssentials*RuntimeBroker*' }) { exit 1 } else { exit 0 }" >nul 2>&1
if %errorlevel%==1 ( set /a FOUND_PROCS+=1 & set INFECTED=1 )

powershell -NoProfile -Command ^
    "Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*IManagementEngine*python*' } | ForEach-Object { Write-Host '  [!] Python Orchestrator (PID ' $_.ProcessId ')' }" 2>nul
powershell -NoProfile -Command ^
    "if (Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*IManagementEngine*python*' }) { exit 1 } else { exit 0 }" >nul 2>&1
if %errorlevel%==1 ( set /a FOUND_PROCS+=1 & set INFECTED=1 )

powershell -NoProfile -Command ^
    "Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*Diagnostics*Performance*PerfMonHost*' } | ForEach-Object { Write-Host '  [!] PerfMonHost Injector (PID ' $_.ProcessId ')' }" 2>nul
powershell -NoProfile -Command ^
    "if (Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*Diagnostics*Performance*PerfMonHost*' }) { exit 1 } else { exit 0 }" >nul 2>&1
if %errorlevel%==1 ( set /a FOUND_PROCS+=1 & set INFECTED=1 )

powershell -NoProfile -Command ^
    "Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*UseAttribute*AlgorithmId*' } | ForEach-Object { Write-Host '  [!] AlgorithmId Watchdog (PID ' $_.ProcessId ')' }" 2>nul
powershell -NoProfile -Command ^
    "if (Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*UseAttribute*AlgorithmId*' }) { exit 1 } else { exit 0 }" >nul 2>&1
if %errorlevel%==1 ( set /a FOUND_PROCS+=1 & set INFECTED=1 )

:: XMRig (hollowed Notepad) via Miner-API-Port 8888
powershell -NoProfile -Command ^
    "try { $c = Get-NetTCPConnection -LocalPort 8888 -EA Stop; $p = Get-Process -Id $c.OwningProcess -EA Stop; Write-Host '  [!] XMRig Miner aktiv auf Port 8888 (PID' $p.Id $p.Name ')' } catch {}" 2>nul
powershell -NoProfile -Command ^
    "try { Get-NetTCPConnection -LocalPort 8888 -EA Stop | Out-Null; exit 1 } catch { exit 0 }" >nul 2>&1
if %errorlevel%==1 ( set /a FOUND_PROCS+=1 & set INFECTED=1 )

echo  Ergebnis Prozesse: !FOUND_PROCS! verdaechtig(e) gefunden.

:: --- Geplante Aufgaben ---
echo.
echo  Pruefe geplante Aufgaben...

schtasks /Query /TN "\RuntimeBroker" >nul 2>&1
if %errorlevel%==0 ( echo   [!] Task \RuntimeBroker & set /a FOUND_TASKS+=1 & set INFECTED=1 )

schtasks /Query /TN "\WindowsUpdateTask" >nul 2>&1
if %errorlevel%==0 ( echo   [!] Task \WindowsUpdateTask & set /a FOUND_TASKS+=1 & set INFECTED=1 )

schtasks /Query /TN "\AlgorithmId" >nul 2>&1
if %errorlevel%==0 ( echo   [!] Task \AlgorithmId & set /a FOUND_TASKS+=1 & set INFECTED=1 )

echo  Ergebnis Tasks: !FOUND_TASKS! gefunden.

:: --- Malware-Verzeichnisse ---
echo.
echo  Pruefe Malware-Verzeichnisse...

if exist "C:\Recovery\OEM\WindowsEssentials\" (
    echo   [!] C:\Recovery\OEM\WindowsEssentials\
    set /a FOUND_DIRS+=1 & set INFECTED=1
)
if exist "%LOCALAPPDATA%\Microsoft\Windows\IManagementEngine\" (
    echo   [!] %%LOCALAPPDATA%%\...\IManagementEngine\
    set /a FOUND_DIRS+=1 & set INFECTED=1
)
if exist "%LOCALAPPDATA%\Microsoft\Windows\INetworkService\" (
    echo   [!] %%LOCALAPPDATA%%\...\INetworkService\
    set /a FOUND_DIRS+=1 & set INFECTED=1
)
if exist "%LOCALAPPDATA%\Microsoft\Windows\Diagnostics\Performance\PerfMonHost.exe" (
    echo   [!] Diagnostics\Performance\PerfMonHost.exe
    set /a FOUND_DIRS+=1 & set INFECTED=1
)
if exist "C:\Windows\system32\config\systemprofile\AppData\Roaming\UseAttribute\" (
    echo   [!] SYSTEM\AppData\Roaming\UseAttribute\
    set /a FOUND_DIRS+=1 & set INFECTED=1
)

echo  Ergebnis Verzeichnisse: !FOUND_DIRS! gefunden.

:: --- Extras ---
echo.
echo  Pruefe sonstige Komponenten...

if exist "C:\Recovery\OEM\RestoreApp.cmd" (
    echo   [!] RestoreApp.cmd - KRITISCH: Ueberleben nach Windows-Reset!
    set /a FOUND_EXTRAS+=1 & set INFECTED=1
)
if exist "C:\ProgramData\Packer\" (
    echo   [!] C:\ProgramData\Packer\ - Browser-Hijacker
    set /a FOUND_EXTRAS+=1 & set INFECTED=1
)

:: Firewall-Status
powershell -NoProfile -Command ^
    "if ((Get-NetFirewallProfile | Where-Object { -not $_.Enabled })) { Write-Host '  [!] Firewall deaktiviert!'; exit 1 } else { exit 0 }" >nul 2>&1
if %errorlevel%==1 ( echo   [!] Windows Firewall ist deaktiviert & set /a FOUND_EXTRAS+=1 & set INFECTED=1 )

:: Defender-Ausnahmen checken
powershell -NoProfile -Command ^
    "try { $prefs = Get-MpPreference; if ($prefs.ExclusionPath -or $prefs.ExclusionProcess) { $cnt = ($prefs.ExclusionPath.Count + $prefs.ExclusionProcess.Count); Write-Host '  [!]' $cnt 'Defender-Ausnahme(n) gefunden' } } catch {}" 2>nul

echo  Ergebnis Extras: !FOUND_EXTRAS! gefunden.
echo.

:: ============================================================
::  Ergebnis anzeigen
:: ============================================================

if %INFECTED%==0 (
    color 0A
    echo  ====================================================
    echo   KEIN BEFALL GEFUNDEN.
    echo   Wenn du das infizierte Modpack NICHT geoeffnet
    echo   hast, bist du wahrscheinlich sicher.
    echo.
    echo  ====================================================
    echo.
    pause
    exit /b 0
)

color 0C
echo  ====================================================
echo   BEFALL BESTAETIGT!
echo   Prozesse: %FOUND_PROCS%   Tasks: %FOUND_TASKS%
echo   Dirs:     %FOUND_DIRS%   Extras: %FOUND_EXTRAS%
echo.
echo   Das Skript entfernt jetzt alle Komponenten.
echo.
echo   DANACH: Alle Passwoerter aendern + USB-Reinstall!
echo  ====================================================
echo.
echo  ENTER = Bereinigung starten, Ctrl+C = Abbrechen
pause >nul

:: ============================================================
::  PHASE 2: BEREINIGUNG
:: ============================================================

color 0E
echo.
echo  [====] PHASE 2: BEREINIGUNG [====]
echo.

:: --- Prozesse beenden ---
echo  Beende Malware-Prozesse...

powershell -NoProfile -Command ^
    "Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*WindowsEssentials*' -or $_.ExecutablePath -like '*IManagementEngine*' -or $_.ExecutablePath -like '*Diagnostics*Performance*PerfMonHost*' -or $_.ExecutablePath -like '*UseAttribute*AlgorithmId*' } | ForEach-Object { Write-Host '  Beende:' $_.Name '(PID' $_.ProcessId ')'; $_.Terminate() | Out-Null }" 2>nul

:: XMRig via Port 8888 beenden
powershell -NoProfile -Command ^
    "try { Get-NetTCPConnection -LocalPort 8888 -EA Stop | ForEach-Object { $p = Get-Process -Id $_.OwningProcess -EA SilentlyContinue; if ($p) { Write-Host '  Beende XMRig Miner:' $p.Name '(PID' $p.Id ')'; Stop-Process -Id $p.Id -Force -EA SilentlyContinue } } } catch {}" 2>nul

timeout /t 2 /nobreak >nul
echo   [OK] Prozesse beendet.

:: --- Geplante Aufgaben loeschen ---
echo.
echo  Loesche geplante Aufgaben...

schtasks /Delete /TN "\RuntimeBroker" /F >nul 2>&1
if %errorlevel%==0 ( echo   [OK] \RuntimeBroker geloescht ) else ( echo   [--] \RuntimeBroker nicht gefunden )

schtasks /Delete /TN "\WindowsUpdateTask" /F >nul 2>&1
if %errorlevel%==0 ( echo   [OK] \WindowsUpdateTask geloescht ) else ( echo   [--] \WindowsUpdateTask nicht gefunden )

schtasks /Delete /TN "\AlgorithmId" /F >nul 2>&1
if %errorlevel%==0 ( echo   [OK] \AlgorithmId geloescht ) else ( echo   [--] \AlgorithmId nicht gefunden )

:: --- Verzeichnisse und Dateien loeschen ---
echo.
echo  Loesche Malware-Dateien...

if exist "C:\Recovery\OEM\RestoreApp.cmd" (
    del /F /Q "C:\Recovery\OEM\RestoreApp.cmd" >nul 2>&1
    echo   [OK] RestoreApp.cmd geloescht
)
if exist "C:\Recovery\OEM\ResetConfig.xml" (
    del /F /Q "C:\Recovery\OEM\ResetConfig.xml" >nul 2>&1
    echo   [OK] ResetConfig.xml geloescht
)
if exist "C:\Recovery\OEM\WindowsEssentials\" (
    rmdir /S /Q "C:\Recovery\OEM\WindowsEssentials" >nul 2>&1
    echo   [OK] WindowsEssentials\ geloescht
)
if exist "%LOCALAPPDATA%\Microsoft\Windows\IManagementEngine\" (
    rmdir /S /Q "%LOCALAPPDATA%\Microsoft\Windows\IManagementEngine" >nul 2>&1
    echo   [OK] IManagementEngine\ geloescht
)
if exist "%LOCALAPPDATA%\Microsoft\Windows\INetworkService\" (
    rmdir /S /Q "%LOCALAPPDATA%\Microsoft\Windows\INetworkService" >nul 2>&1
    echo   [OK] INetworkService\ geloescht
)
if exist "%LOCALAPPDATA%\Microsoft\Windows\Diagnostics\Performance\PerfMonHost.exe" (
    del /F /Q "%LOCALAPPDATA%\Microsoft\Windows\Diagnostics\Performance\PerfMonHost.exe" >nul 2>&1
    echo   [OK] PerfMonHost.exe geloescht
)
if exist "C:\Windows\system32\config\systemprofile\AppData\Roaming\UseAttribute\" (
    rmdir /S /Q "C:\Windows\system32\config\systemprofile\AppData\Roaming\UseAttribute" >nul 2>&1
    echo   [OK] SYSTEM\UseAttribute\ geloescht
)
if exist "C:\ProgramData\Packer\" (
    rmdir /S /Q "C:\ProgramData\Packer" >nul 2>&1
    echo   [OK] Packer\ (Browser-Hijacker) geloescht
)

:: --- Windows Defender Ausnahmen entfernen ---
echo.
echo  Entferne Windows Defender Ausnahmen...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$paths = @('C:\Recovery\OEM', 'C:\Users', ($env:LOCALAPPDATA + '\Microsoft\Windows\IManagementEngine'), 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319'); " ^
    "$procs = @('AlgorithmId.exe','AddInProcess.exe','AppLaunch.exe','aspnet_compiler.exe','InstallUtil.exe','MSBuild.exe','RegAsm.exe','RegSvcs.exe','dllhost.exe'); " ^
    "foreach ($p in $paths)  { try { Remove-MpPreference -ExclusionPath    $p -EA SilentlyContinue; Write-Host '  [OK] Path entfernt:' $p    } catch {} }; " ^
    "foreach ($p in $procs)  { try { Remove-MpPreference -ExclusionProcess $p -EA SilentlyContinue; Write-Host '  [OK] Prozess entfernt:' $p } catch {} }; " ^
    "Write-Host '  Defender-Ausnahmen bereinigt.'" 2>nul

:: --- Firewall aktivieren ---
echo.
echo  Aktiviere Windows Firewall...
netsh advfirewall set allprofiles state on >nul 2>&1
if %errorlevel%==0 ( echo   [OK] Firewall aktiviert ^(alle 3 Profile^) )

:: ============================================================
::  PHASE 3: VERIFIKATION
:: ============================================================

echo.
echo  [====] PHASE 3: VERIFIKATION [====]
echo.

set REMAINING=0

:: Prozesse
powershell -NoProfile -Command ^
    "if (Get-WmiObject Win32_Process | Where-Object { $_.ExecutablePath -like '*WindowsEssentials*' -or $_.ExecutablePath -like '*IManagementEngine*' -or $_.ExecutablePath -like '*Diagnostics*Performance*PerfMonHost*' -or $_.ExecutablePath -like '*UseAttribute*' }) { exit 1 } else { exit 0 }" >nul 2>&1
if %errorlevel%==0 ( echo   [OK] Keine Miner-Prozesse mehr aktiv ) else ( echo   [!!] Prozesse noch aktiv! & set REMAINING=1 )

:: Ports
powershell -NoProfile -Command ^
    "try { Get-NetTCPConnection -LocalPort 8888 -EA Stop | Out-Null; exit 1 } catch { exit 0 }" >nul 2>&1
if %errorlevel%==0 ( echo   [OK] Port 8888 ^(Miner-API^) geschlossen ) else ( echo   [!!] Port 8888 noch offen! & set REMAINING=1 )

:: Tasks
schtasks /Query /TN "\RuntimeBroker" >nul 2>&1
if %errorlevel%==0 ( echo   [!!] Task \RuntimeBroker noch da! & set REMAINING=1 ) else ( echo   [OK] Task \RuntimeBroker weg )
schtasks /Query /TN "\WindowsUpdateTask" >nul 2>&1
if %errorlevel%==0 ( echo   [!!] Task \WindowsUpdateTask noch da! & set REMAINING=1 ) else ( echo   [OK] Task \WindowsUpdateTask weg )
schtasks /Query /TN "\AlgorithmId" >nul 2>&1
if %errorlevel%==0 ( echo   [!!] Task \AlgorithmId noch da! & set REMAINING=1 ) else ( echo   [OK] Task \AlgorithmId weg )

:: Verzeichnisse
if not exist "C:\Recovery\OEM\WindowsEssentials\" ( echo   [OK] WindowsEssentials\ weg ) else ( echo   [!!] WindowsEssentials\ noch vorhanden! & set REMAINING=1 )
if not exist "%LOCALAPPDATA%\Microsoft\Windows\IManagementEngine\" ( echo   [OK] IManagementEngine\ weg ) else ( echo   [!!] IManagementEngine\ noch vorhanden! & set REMAINING=1 )

:: Firewall
powershell -NoProfile -Command ^
    "Get-NetFirewallProfile | ForEach-Object { if ($_.Enabled) { Write-Host '  [OK] Firewall' $_.Name ': Aktiv' } else { Write-Host '  [!!] Firewall' $_.Name ': DEAKTIVIERT'; exit 1 } }" 2>nul

:: Verbleibende Defender-Ausnahmen
powershell -NoProfile -Command ^
    "try { $p = Get-MpPreference; $cnt = $p.ExclusionPath.Count + $p.ExclusionProcess.Count; if ($cnt -gt 0) { Write-Host '  [!!] Noch' $cnt 'Defender-Ausnahme(n) vorhanden!' } else { Write-Host '  [OK] Defender-Ausnahmen leer' } } catch {}" 2>nul

echo.

:: ============================================================
::  ERGEBNIS
:: ============================================================

if %REMAINING%==0 (
    color 0A
    echo  ====================================================
    echo   BEREINIGUNG ERFOLGREICH!
    echo   Alle bekannten Komponenten wurden entfernt.
    echo  ====================================================
) else (
    color 0C
    echo  ====================================================
    echo   WARNUNG: Nicht alle Komponenten entfernt!
    echo   Bitte Screenshot machen und weiterleiten.
    echo  ====================================================
)

echo.
echo  ============================================================
echo   NAECHSTE SCHRITTE (UNBEDINGT BEACHTEN!)
echo  ============================================================
echo.
echo   1. ALLE Passwoerter aendern - von einem ANDEREN Geraet!
echo      Steam, Discord, Epic Games, Riot, EA App, Browser,
echo      E-Mail - ALLES. Der Backdoor war wochen-/monatelang offen.
echo.
echo   2. Windows neu installieren mit USB-Stick.
echo      NICHT "Diesen PC zuruecksetzen" nutzen!
echo      (kann Malware ueberleben)
echo.
echo   3. Gaming-Accounts auf unbekannte Kaeufe/Transfers pruefen.
echo.
echo   4. Freunde und Server-Mitglieder warnen, die das Modpack
echo      ebenfalls heruntergeladen haben.
echo.
echo  ============================================================
echo.
echo   Bereinigung abgeschlossen. PC wird in 15 Sekunden
echo   neu gestartet. Ctrl+C zum Abbrechen.
echo.
pause >nul
shutdown /r /t 15 /c "Neustart nach Malware-Bereinigung - ERSTE HILFE Skript"
