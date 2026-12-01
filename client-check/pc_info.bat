@echo off
chcp 65001 >nul

REM Тема: Диагностика и аудит клиентского компьютера (Часть 2)
REM Студент: Мунина Варвара
REM Дата: 01.12.2026

set "REPORT=%~dp0pc_report.txt"
> "%REPORT%" call :log "============================================"
>> "%REPORT%" call :log "        АУДИТ КОМПЬЮТЕРА"
>> "%REPORT%" call :log "Дата: %DATE% %TIME%"
>> "%REPORT%" call :log "============================================"

call :log "============================================"
call :log "        АУДИТ КОМПЬЮТЕРА"
call :log "Дата: %DATE% %TIME%"
call :log "============================================"

REM ============================================
REM Сведения об ОС
REM ============================================
set "OS_Caption="
set "OS_Version="
call :log "--- Операционная система ---"
for /f "tokens=*" %%A in ('powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).Caption"') do set "OS_Caption=%%A"
for /f "tokens=*" %%A in ('powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).Version"') do set "OS_Version=%%A"
if defined OS_Caption ( call :log "Система: %OS_Caption%" ) else ( call :log "Не удалось получить данные об ОС." )
if defined OS_Version ( call :log "Версия: %OS_Version%" ) else ( call :log "Не удалось получить версию ОС." )
call :log ""

REM ============================================
REM Процессор
REM ============================================
set "CPU_Name="
call :log "--- Процессор ---"
for /f "tokens=*" %%A in ('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).Name"') do set "CPU_Name=%%A"
if defined CPU_Name ( call :log "Модель: %CPU_Name%" ) else ( call :log "Не удалось получить данные о процессоре." )
call :log ""

REM ============================================
REM Оперативная память
REM ============================================
set "TotalGB="
set "FreeGB="
call :log "--- Оперативная память ---"
for /f "tokens=*" %%A in ('powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_OperatingSystem).TotalVisibleMemorySize / 1MB)"') do set "TotalGB=%%A"
for /f "tokens=*" %%A in ('powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB)"') do set "FreeGB=%%A"
if defined TotalGB ( call :log "Всего памяти: %TotalGB% ГБ" ) else ( call :log "Не удалось получить данные о памяти." )
if defined FreeGB ( call :log "Свободно: %FreeGB% ГБ" ) else ( call :log "Не удалось получить данные о свободной памяти." )
call :log ""

REM ============================================
REM Диск C
REM ============================================
set "DiskTotalGB="
set "DiskFreeGB="
call :log "--- Диск C ---"
for /f "tokens=*" %%A in ('powershell -NoProfile -Command "[math]::Floor(((Get-PSDrive C).Used + (Get-PSDrive C).Free) / 1GB)"') do set "DiskTotalGB=%%A"
for /f "tokens=*" %%A in ('powershell -NoProfile -Command "[math]::Floor((Get-PSDrive C).Free / 1GB)"') do set "DiskFreeGB=%%A"
if defined DiskTotalGB ( call :log "Общий размер: %DiskTotalGB% ГБ" ) else ( call :log "Не удалось получить данные о диске." )
if defined DiskFreeGB ( call :log "Свободно: %DiskFreeGB% ГБ" ) else ( call :log "Не удалось получить данные о свободном месте." )
call :log ""

REM ============================================
REM Сбор списка программ (во временный файл)
REM ============================================
set "APPS_FILE=%TEMP%\apps_list.txt"
set "APPS_SORTED=%TEMP%\apps_sorted.txt"
call :log "Сбор списка установленных программ, подождите..."
> "%APPS_FILE%" (
    for /f "tokens=2*" %%A in ('reg query "HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName 2^>nul ^| findstr "DisplayName"') do echo %%B
    for /f "tokens=2*" %%A in ('reg query "HKLM\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName 2^>nul ^| findstr "DisplayName"') do echo %%B
)
powershell -NoProfile -Command "Get-Content '%APPS_FILE%' | Sort-Object -Unique | Set-Content '%APPS_SORTED%'"
call :log "Сбор завершен. Найдено уникальных программ: " 
for /f %%A in ('type "%APPS_SORTED%" ^| find /c /v ""') do call :log "%%A"

REM ============================================
REM Анализ базового ПО (Белый список)
REM ============================================
call :log ""
call :log "--- Анализ базового ПО ---"
call :log "Проверка наличия необходимого ПО для офисной работы:"

call :check_white "Office LibreOffice OpenOffice МойОфис" "Офисный пакет" "Не обнаружен офисный пакет. Рекомендуется установить Microsoft Office, LibreOffice или МойОфис."
call :check_white "7-Zip WinRAR WinZip" "Архиватор" "Не обнаружен архиватор. Для работы с вложениями в почте рекомендуется установить 7-Zip или WinRAR."
call :check_white "Acrobat Foxit SumatraPDF" "PDF-ридер" "Не обнаружена программа для чтения PDF. Рекомендуется установить Adobe Acrobat Reader, Foxit Reader или SumatraPDF."
call :check_white "Chrome Firefox Edge Яндекс" "Браузер" "Не обнаружен браузер. Рекомендуется установить Google Chrome, Mozilla Firefox или Яндекс.Браузер."
call :check_white "Defender Kaspersky ESET Dr.Web" "Антивирус" "Не обнаружен антивирус. Рекомендуется проверить наличие и активность защитного ПО (например, Kaspersky, ESET, Dr.Web)."

REM ============================================
REM Анализ излишнего ПО (Черный список)
REM ============================================
call :log ""
call :log "--- Анализ излишнего ПО ---"
call :log "Внимание: вывод является рекомендацией к проверке, а не указанием к удалению."
call :log ""

call :check_black "Steam Epic Games GOG Origin Ubisoft Battle.net Riot game gaming" "Игровое ПО и платформы"
call :check_black "torrent uTorrent BitTorrent qBittorrent Vuze" "Торрент-клиенты"
call :check_black "Discord Telegram WhatsApp Viber Skype" "Мессенджеры (личное общение)"
call :check_black "Wallpaper Engine OBS Soundpad VLC Media Player" "Развлечения и мультимедиа"

REM ============================================
REM Завершение работы
REM ============================================
call :log ""
call :log "============================================"
call :log "Аудит завершен."
call :log "Отчет сохранен в: %REPORT%"
call :log "============================================"
call :log "Временные файлы удалены."

if exist "%APPS_FILE%" del "%APPS_FILE%"
if exist "%APPS_SORTED%" del "%APPS_SORTED%"

pause
exit /b

REM ============================================
REM ПОДПРОГРАММЫ
REM ============================================

:log
echo(%~1
>> "%REPORT%" echo(%~1
exit /b

:check_white
set "CAT_NAME=%~2"
set "CAT_MISSING=%~3"
findstr /i /c:"%~1" "%APPS_SORTED%" >nul
if errorlevel 1 (
    call :log "[!] %CAT_NAME%: %CAT_MISSING%"
) else (
    for /f "tokens=*" %%A in ('findstr /i /c:"%~1" "%APPS_SORTED%"') do call :log "[+] %CAT_NAME%: Обнаружено - %%A"
)
exit /b

:check_black
set "CAT_NAME=%~2"
echo --- %CAT_NAME% ---
>> "%REPORT%" echo --- %CAT_NAME% ---
findstr /i /c:"%~1" "%APPS_SORTED%" >nul
if errorlevel 1 (
    call :log "Не обнаружено."
) else (
    for /f "tokens=*" %%A in ('findstr /i /c:"%~1" "%APPS_SORTED%"') do call :log "[?] Найдено: %%A"
)
call :log ""
exit /b
