@echo off
@chcp 65001 >nul
setlocal enabledelayedexpansion

:: --- Закрываем Thunderbird ---
echo Закрытие Thunderbird...
taskkill /IM thunderbird.exe /F >nul 2>&1

:: --- Определяем пути ---
set "USERNAME=%USERNAME%"
set "USERDOCS=%USERPROFILE%\Documents"
set "SIGDIR=%USERDOCS%\Thunderbird"
set "SIGFILE=signature.html"
set "SIGPATH=%SIGDIR%\%SIGFILE%"
set "PROFILE_DIR=%APPDATA%\Thunderbird\Profiles"
set "COMPUTERNAME=%COMPUTERNAME%"

:: --- Создаем папку Thunderbird в Документах ---
mkdir "%SIGDIR%" >nul 2>&1

:: --- Ищем HTML-файл с подписью рядом с BAT-файлом ---
set "HTMLFILE="
for %%f in (signature*.html) do (
    set "HTMLFILE=%%~f"
    goto :found_html
)

echo [ОШИБКА] HTML-файл подписи не найден.
goto :end

:found_html
:: --- Копируем HTML-файл и переименовываем ---
copy "%HTMLFILE%" "%SIGPATH%" /Y >nul
echo Подпись скопирована в: %SIGPATH%

:: --- Поиск профиля Thunderbird и обновление prefs.js ---
set "FOUND=0"
for /D %%d in ("%PROFILE_DIR%\*.default-release" "%PROFILE_DIR%\*.default" "%PROFILE_DIR%\*.default-esr" "%PROFILE_DIR%\*.profile") do (
    if exist "%%~fd\prefs.js" (
        set "PROFILE=%%~fd"
        call :update_prefs
        set "FOUND=1"
    )
)

if "%FOUND%"=="0" (
    echo [ОШИБКА] Профиль Thunderbird не найден.
)

goto :after_profiles

:update_prefs
echo Обновление профиля: %PROFILE%

set "PREFS=%PROFILE%\prefs.js"
set "TEMP=%PROFILE%\prefs_temp.js"

:: Удаляем старые строки сигнатуры
(
    for /f "usebackq delims=" %%L in ("%PREFS%") do (
        set "line=%%L"
        echo !line! | findstr /b /c:"user_pref(\"mail.identity.id1.sig_file-rel\"" >nul
        if errorlevel 1 (
            echo !line!
        )
    )
) > "%TEMP%"

:: Перемещаем новый файл на место prefs.js
move /Y "%TEMP%" "%PREFS%" >nul

:: Добавляем настройки подписи
>>"%PREFS%" echo user_pref("mail.identity.id1.attach_signature", true);
>>"%PREFS%" echo user_pref("mail.identity.id1.sig_file", "%SIGPATH:\=\\%");

exit /b

:after_profiles

:: Формируем строку данных — обязательно обернуть в кавычки и экранировать амперсанд
set "DATA=username=%USERNAME%&computername=%COMPUTERNAME%"

:: Отправка через PowerShell
powershell -Command "Invoke-WebRequest -Uri 'http://192.168.94.206:5001' -Method POST -Body '%DATA%' -ContentType 'application/x-www-form-urlencoded' | Out-Null"

echo Готово: подпись установлена и настройки обновлены.
echo Ожидайте закрытия программы.

timeout /t 2 /nobreak >nul

:: Удаление самого батника
del "%~f0"