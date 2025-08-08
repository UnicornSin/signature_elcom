@echo on
cd /D "C:\project_sign"


:: Запуск второго скрипта в отдельном PowerShell-окне
start powershell -ExecutionPolicy Bypass -NoExit -Command "python '%~dp0logTakeServer.py'"

:: Пауза 2 секунды
timeout /t 2 /nobreak >nul


:: Запуск первого Python-скрипта
python app.py
pause