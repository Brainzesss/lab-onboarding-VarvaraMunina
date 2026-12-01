@echo off
chcp 65001 >nul

REM Тема: Инструментальные средства ревьюирования, проверки на стороне клиента.
REM Студент: [Мунина] Варвара
REM Дата: 01.12.2026

echo ============================================
echo         Диагностика компьютера
echo ============================================
echo.
>> "%~dp0pc_report.txt" echo Диагностика компьютера
>> "%~dp0pc_report.txt" echo ============================================

REM Сведения об операционной системе
echo --- Операционная система ---
wmic os get Caption, Version /format:list
>> "%~dp0pc_report.txt" echo --- Операционная система ---
wmic os get Caption, Version /format:list >> "%~dp0pc_report.txt"
echo.

REM Сведения о процессоре
echo --- Процессор ---
wmic cpu get Name /value | findstr "Name"
>> "%~dp0pc_report.txt" echo --- Процессор ---
wmic cpu get Name /value | findstr "Name" >> "%~dp0pc_report.txt"
echo.

REM Сведения об оперативной памяти
echo --- Оперативная память ---
for /f "tokens=2 delims==" %%A in ('wmic OS get TotalVisibleMemorySize /value ^| findstr "="') do set TotalMem=%%A
for /f "tokens=2 delims==" %%A in ('wmic OS get FreePhysicalMemory /value ^| findstr "="') do set FreeMem=%%A
set /a TotalGB=%TotalMem% / 1048576
set /a FreeGB=%FreeMem% / 1048576
echo Всего памяти: %TotalGB% ГБ
echo Свободно памяти: %FreeGB% ГБ
>> "%~dp0pc_report.txt" echo --- Оперативная память ---
>> "%~dp0pc_report.txt" echo Всего памяти: %TotalGB% ГБ
>> "%~dp0pc_report.txt" echo Свободно памяти: %FreeGB% ГБ
echo.

REM Свободное место на диске C
echo --- Диск C ---
for /f "tokens=2 delims==" %%A in ('wmic logicaldisk where "DeviceID='C:'" get Size /value ^| findstr "="') do set TotalDisk=%%A
for /f "tokens=2 delims==" %%A in ('wmic logicaldisk where "DeviceID='C:'" get FreeSpace /value ^| findstr "="') do set FreeDisk=%%A
set /a DiskTotalGB=%TotalDisk% / 1073741824
set /a DiskFreeGB=%FreeDisk% / 1073741824
echo Общий размер: %DiskTotalGB% ГБ
echo Свободно: %DiskFreeGB% ГБ
>> "%~dp0pc_report.txt" echo --- Диск C ---
>> "%~dp0pc_report.txt" echo Общий размер: %DiskTotalGB% ГБ
>> "%~dp0pc_report.txt" echo Свободно: %DiskFreeGB% ГБ
echo.

REM Список установленных программ
echo --- Установленные программы ---
>> "%~dp0pc_report.txt" echo --- Установленные программы ---
echo Идёт поиск программ, это может занять несколько минут...
reg query "HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName | findstr "DisplayName" >> "%~dp0pc_report.txt"
reg query "HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName | findstr "DisplayName"
reg query "HKLM\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName | findstr "DisplayName" >> "%~dp0pc_report.txt"
reg query "HKLM\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName | findstr "DisplayName"
echo.

echo ============================================
echo Отчёт сохранён.
>> "%~dp0pc_report.txt" echo Отчёт сохранён.
pause
