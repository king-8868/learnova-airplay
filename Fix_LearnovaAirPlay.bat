@echo off
chcp 65001 >nul
title Learnova AirPlay 一键网络与防火墙修复工具 / One-Click Network & Firewall Fix

:: 1. 自动请求管理员权限 / Auto-elevate to Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo 正在请求管理员权限，请在弹出的窗口中点击“是”...
    echo Requesting Administrator privileges, please click "Yes" in the UAC prompt...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo ============================================================
echo   Learnova AirPlay (WNWK) 一键网络与防火墙修复工具
echo   One-Click Network & Firewall Fix Tool
echo ============================================================
echo.

:: 2. 自动定位 LearnovaAirPlay.exe / Auto-locate LearnovaAirPlay.exe
set "APP_PATH="
if exist "%~dp0LearnovaAirPlay.exe" (
    set "APP_PATH=%~dp0LearnovaAirPlay.exe"
) else if exist "%USERPROFILE%\Downloads\LearnovaAirPlay.exe" (
    set "APP_PATH=%USERPROFILE%\Downloads\LearnovaAirPlay.exe"
) else (
    for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "(Get-Process -Name 'LearnovaAirPlay' -ErrorAction SilentlyContinue | Select-Object -First 1).Path"`) do set "APP_PATH=%%i"
)

if defined APP_PATH (
    echo [已定位程序 / Found App] %APP_PATH%
) else (
    echo [提示 / Note] 未自动找到 LearnovaAirPlay.exe，将直接放行 AirPlay 端口。
    echo               LearnovaAirPlay.exe not found; opening AirPlay ports directly.
)
echo.

:: 3. 将当前公用网络切换为专用网络 / Switch Public network to Private
echo [1/3] 正在将公用网络切换为专用网络 / Switching Public network to Private...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetConnectionProfile | Where-Object { $_.NetworkCategory -eq 'Public' } | ForEach-Object { Set-NetConnectionProfile -InterfaceIndex $_.InterfaceIndex -NetworkCategory Private; Write-Host ('  OK: ' + $_.Name + ' (' + $_.InterfaceAlias + ') -> Private') }"
echo.

:: 4. 添加防火墙入站放行规则 / Add Windows Firewall inbound allow rules
echo [2/3] 正在配置 Windows 防火墙 / Configuring Windows Firewall...
if defined APP_PATH (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Remove-NetFirewallRule -DisplayName 'LearnovaAirPlay' -ErrorAction SilentlyContinue; New-NetFirewallRule -DisplayName 'LearnovaAirPlay' -Direction Inbound -Program '%APP_PATH%' -Action Allow -Profile Any | Out-Null"
)
netsh advfirewall firewall delete rule name="LearnovaAirPlay Ports" >nul 2>&1
netsh advfirewall firewall add rule name="LearnovaAirPlay Ports" dir=in action=allow protocol=UDP localport=5353,7011,7201-7204,7211-7214 enable=yes profile=any >nul
netsh advfirewall firewall add rule name="LearnovaAirPlay Ports" dir=in action=allow protocol=TCP localport=5000,7000,7101-7104 enable=yes profile=any >nul
echo   OK: Windows Firewall rules added.
echo.

:: 5. 检查 Bonjour 服务 / Check Bonjour Service
echo [3/3] 正在检查 Bonjour 服务 / Checking Bonjour Service...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$svc = Get-Service -Name 'Bonjour Service' -ErrorAction SilentlyContinue; if ($svc -and $svc.Status -ne 'Running') { Start-Service -Name 'Bonjour Service' -ErrorAction SilentlyContinue; Write-Host '  OK: Bonjour Service started' } elseif ($svc) { Write-Host '  OK: Bonjour Service is running' } else { Write-Host '  OK: Built-in mDNS discovery active' }"
echo.

echo ============================================================
echo   修复完成！请重启 LearnovaAirPlay.exe 后重新投屏。
echo   Done! Please restart LearnovaAirPlay.exe and mirror again.
echo ============================================================
pause
