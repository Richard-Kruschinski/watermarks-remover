@echo off
rem Text markieren und mit Strg+C kopieren, dann diese Datei doppelklicken.
rem Das Ergebnis wird angezeigt und liegt danach in der Zwischenablage (Strg+V).
chcp 65001 >nul
setlocal

rem --- Einstellungen -----------------------------------------------------
set "WATERMARKS_REWRITE_BACKEND=ollama"
set "WATERMARKS_REWRITE_MODEL=qwen2.5:14b"
set "WATERMARKS_REWRITE_BASE_URL=http://127.0.0.1:11434"
rem Maximale Wartezeit auf Ollama in Sekunden (langsamer PC: eher hoeher)
set "TIMEOUT_SEKUNDEN=900"
rem -----------------------------------------------------------------------

set "IN=%TEMP%\umschreiben_eingabe.txt"
set "OUT=%TEMP%\umschreiben_ergebnis.txt"

powershell -NoProfile -Command "$t = Get-Clipboard -Raw; if ([string]::IsNullOrWhiteSpace($t)) { exit 1 }; [IO.File]::WriteAllText($env:IN, $t, (New-Object Text.UTF8Encoding $false))"
if errorlevel 1 goto leer

echo Schreibe den Text aus der Zwischenablage um  (Modell: %WATERMARKS_REWRITE_MODEL%) ...
echo Das kann bei langen Texten ein paar Minuten dauern.
echo.
py "%~dp0service\scripts\rewrite_text.py" - --timeout %TIMEOUT_SEKUNDEN% < "%IN%" > "%OUT%"
if errorlevel 1 goto fehler

powershell -NoProfile -Command "Set-Clipboard -Value ([IO.File]::ReadAllText($env:OUT, [Text.Encoding]::UTF8))"

echo.
echo ===================== ERGEBNIS =====================
type "%OUT%"
echo ====================================================
echo.
echo Das Ergebnis liegt jetzt in der Zwischenablage. Mit Strg+V einfügen.
echo Bitte vor dem Verwenden durchlesen!
echo.
pause
exit /b 0

:leer
echo In der Zwischenablage ist kein Text.
echo Markiere zuerst den Text, kopiere ihn mit Strg+C und starte diese Datei dann erneut.
echo.
pause
exit /b 1

:fehler
echo.
echo FEHLER beim Umschreiben. Läuft Ollama?
echo.
pause
exit /b 1
