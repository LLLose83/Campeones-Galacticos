@echo off
setlocal EnableExtensions
rem ===========================================================================
rem  exportar_exe.bat - Exporta Campeones Galacticos a un .exe de Windows (D-055)
rem
rem  Uso: doble clic. Deja en builds\ el juego ("Campeones Galacticos.exe", con
rem  tilde en la a), LEEME.txt y la carpeta licencias.
rem
rem  Necesita Godot 4.7.2 y sus plantillas de exportacion (en el editor:
rem  Editor - Manage Export Templates - Download and Install). Busca Godot en la
rem  variable GODOT y en las carpetas habituales; si no lo encuentra, pide la ruta.
rem ===========================================================================

set "RAIZ=%~dp0"
set "PROYECTO=%RAIZ%godot"
set "SALIDA=%RAIZ%builds"
set "PLANTILLA=%APPDATA%\Godot\export_templates\4.7.2.stable\windows_release_x86_64.exe"
set "TEMPORAL=CampeonesGalacticos.exe"
set "EJE=Godot_v4.7.2-stable_win64"

echo.
echo  Exportando Campeones Galacticos a un .exe de Windows...
echo.

rem --- 1. Godot 4.7.2 (mejor la version _console: espera y muestra los mensajes)
if defined GODOT if exist "%GODOT%" goto :godot_ok
set "GODOT="
for %%D in ("%USERPROFILE%\Downloads" "%USERPROFILE%\Desktop" "%USERPROFILE%\Documents" "C:\Godot" "%ProgramFiles%\Godot" "%LOCALAPPDATA%\Programs\Godot") do call :buscar "%%~D"
if defined GODOT goto :godot_ok
echo  No encuentro Godot 4.7.2.
set /p "GODOT=  Arrastra aqui el ejecutable de Godot 4.7.2 y pulsa Enter: "
if not defined GODOT goto :error
set "GODOT=%GODOT:"=%"
if exist "%GODOT%" goto :godot_ok
echo.
echo  ERROR: no existe "%GODOT%".
goto :error
:godot_ok
echo  Godot: %GODOT%

rem --- 2. Plantillas de exportacion
if not exist "%PLANTILLA%" (
  echo.
  echo  ERROR: faltan las plantillas de exportacion de Godot 4.7.2.
  echo  Abre el proyecto en Godot y ve a Editor - Manage Export Templates - Download and Install.
  goto :error
)

rem --- 3. Exportar. Godot recibe un nombre sin tilde y PowerShell lo renombra.
if not exist "%SALIDA%" mkdir "%SALIDA%"
if exist "%SALIDA%\%TEMPORAL%" del /q "%SALIDA%\%TEMPORAL%"
if exist "%SALIDA%\Campeones Gal*cticos.exe" del /q "%SALIDA%\Campeones Gal*cticos.exe"
echo  Exportando. La primera vez tarda unos minutos...
echo.
rem Sin bloques con parentesis alrededor de la ruta de Godot: si la ruta los tiene, cmd falla.
echo "%GODOT%" | findstr /i /c:"_console.exe" >nul
if errorlevel 1 goto :exportar_esperando
"%GODOT%" --headless --path "%PROYECTO%" --export-release "Windows Desktop" "%SALIDA%\%TEMPORAL%"
goto :exportado
:exportar_esperando
start "" /wait "%GODOT%" --headless --path "%PROYECTO%" --export-release "Windows Desktop" "%SALIDA%\%TEMPORAL%"
:exportado
if not exist "%SALIDA%\%TEMPORAL%" (
  echo.
  echo  ERROR: Godot no creo el .exe. Mira los mensajes de arriba.
  goto :error
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Rename-Item -LiteralPath '%SALIDA%\%TEMPORAL%' -NewName ('Campeones Gal' + [char]0x00E1 + 'cticos.exe')"
if errorlevel 1 echo  AVISO: no se pudo poner la tilde; el juego queda como %TEMPORAL%.

rem --- 4. LEEME y licencias
copy /y "%RAIZ%exportar\LEEME.txt" "%SALIDA%\LEEME.txt" >nul
if not exist "%SALIDA%\licencias\fuentes" mkdir "%SALIDA%\licencias\fuentes"
copy /y "%RAIZ%exportar\licencias\Godot.txt" "%SALIDA%\licencias\Godot.txt" >nul
copy /y "%PROYECTO%\assets\fonts\*-OFL.txt" "%SALIDA%\licencias\fuentes\" >nul

echo.
echo  Listo. Esta en %SALIDA%:
dir /b "%SALIDA%"
echo.
pause
exit /b 0

:buscar
rem Busca el ejecutable de Godot en la carpeta %1 y en su subcarpeta del zip.
if defined GODOT exit /b 0
if exist "%~1\%EJE%_console.exe" set "GODOT=%~1\%EJE%_console.exe" & exit /b 0
if exist "%~1\%EJE%\%EJE%_console.exe" set "GODOT=%~1\%EJE%\%EJE%_console.exe" & exit /b 0
if exist "%~1\%EJE%.exe" set "GODOT=%~1\%EJE%.exe" & exit /b 0
if exist "%~1\%EJE%\%EJE%.exe" set "GODOT=%~1\%EJE%\%EJE%.exe" & exit /b 0
exit /b 0

:error
echo.
pause
exit /b 1
