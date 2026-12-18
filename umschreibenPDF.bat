@echo off
rem Zieh eine oder mehrere Textdateien auf diese Datei.
rem Das Ergebnis landet daneben als <name>.rewritten.<endung>.
chcp 65001 >nul
setlocal

rem --- Einstellungen -----------------------------------------------------
set "WATERMARKS_REWRITE_BACKEND=ollama"
set "WATERMARKS_REWRITE_MODEL=qwen2.5:14b"
set "WATERMARKS_REWRITE_BASE_URL=http://127.0.0.1:11434"
rem Maximale Wartezeit auf Ollama in Sekunden (langsamer PC: eher hoeher)
set "TIMEOUT_SEKUNDEN=900"
rem -----------------------------------------------------------------------

if "%~1"=="" (
  echo Zieh eine Textdatei auf umschreiben.bat, um sie umschreiben zu lassen.
  pause
  exit /b 1
)

:next
if "%~1"=="" goto done
echo.
echo Schreibe um: %~nx1  (Modell: %WATERMARKS_REWRITE_MODEL%)
py "%~dp0service\scripts\rewrite_text.py" - --timeout %TIMEOUT_SEKUNDEN% < "%~1" > "%~dpn1.rewritten%~x1"
if errorlevel 1 (
  echo FEHLER bei %~nx1
  del "%~dpn1.rewritten%~x1" 2>nul
) else (
  echo Fertig: %~dpn1.rewritten%~x1
)
shift
goto next

:done
echo.
pause
