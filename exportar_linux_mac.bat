@echo off
setlocal EnableExtensions
rem ===========================================================================
rem  exportar_linux_mac.bat - Exporta el port para Linux y para Mac (D-065)
rem
rem  Uso: doble clic. Deja en builds\:
rem    CampeonesGalacticos-Linux.tar.gz  Linux de 64 bits
rem    CampeonesGalacticos-Mac.zip       Mac con chip Apple o con procesador Intel
rem    LEEME-Mac.txt                     para mandarlo junto al .zip de Mac
rem
rem  Necesita Godot 4.7.2 y sus plantillas de exportacion, como exportar_exe.bat.
rem  El .exe de Windows se exporta con exportar_exe.bat.
rem ===========================================================================

set "RAIZ=%~dp0"
set "PROYECTO=%RAIZ%godot"
set "SALIDA=%RAIZ%builds"
set "PLANTILLAS=%APPDATA%\Godot\export_templates\4.7.2.stable"
set "EJE=Godot_v4.7.2-stable_win64"
set "CARPETA=%SALIDA%\linux\CampeonesGalacticos"
set "JUEGO=CampeonesGalacticos.x86_64"
set "MAC=%SALIDA%\CampeonesGalacticos-Mac.zip"
set "TARGZ=%SALIDA%\CampeonesGalacticos-Linux.tar.gz"

echo.
echo  Exportando Campeones Galacticos para Linux y Mac...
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
if not exist "%PLANTILLAS%\linux_release.x86_64" goto :sin_plantillas
if not exist "%PLANTILLAS%\macos.zip" goto :sin_plantillas

rem --- 3. Linux
if not exist "%CARPETA%\licencias\fuentes" mkdir "%CARPETA%\licencias\fuentes"
if exist "%CARPETA%\%JUEGO%" del /q "%CARPETA%\%JUEGO%"
if exist "%TARGZ%" del /q "%TARGZ%"
echo.
echo  [1/3] Linux. La primera vez Godot prepara las texturas otra vez: puede tardar
echo        bastante (20 minutos o mas). No cierres esta ventana.
echo.
call :exportar "Linux" "%CARPETA%\%JUEGO%"
if not exist "%CARPETA%\%JUEGO%" goto :no_exporto
copy /y "%RAIZ%exportar\LEEME-Linux.txt" "%CARPETA%\LEEME.txt" >nul
copy /y "%RAIZ%exportar\licencias\Godot.txt" "%CARPETA%\licencias\Godot.txt" >nul
copy /y "%PROYECTO%\assets\fonts\*-OFL.txt" "%CARPETA%\licencias\fuentes\" >nul

rem linux.mtree marca el juego como ejecutable: Windows no guarda ese permiso.
echo.
echo  [2/3] Comprimiendo la version de Linux...
pushd "%SALIDA%\linux"
"%SystemRoot%\System32\tar.exe" -czf "%TARGZ%" "@%RAIZ%exportar\linux.mtree" CampeonesGalacticos/LEEME.txt CampeonesGalacticos/licencias
if errorlevel 1 echo  AVISO: no se pudo comprimir. El juego de Linux queda en %CARPETA%.
popd

rem --- 4. Mac
echo.
echo  [3/3] Mac...
echo.
if exist "%MAC%" del /q "%MAC%"
call :exportar "macOS" "%MAC%"
if not exist "%MAC%" goto :no_exporto
copy /y "%RAIZ%exportar\LEEME-Mac.txt" "%SALIDA%\LEEME-Mac.txt" >nul

echo.
echo  Listo. Esta en %SALIDA%:
dir /b "%SALIDA%"
echo.
pause
exit /b 0

:exportar
rem Sin bloques con parentesis alrededor de la ruta de Godot: si la ruta los tiene, cmd falla.
echo "%GODOT%" | findstr /i /c:"_console.exe" >nul
if errorlevel 1 goto :exportar_esperando
"%GODOT%" --headless --path "%PROYECTO%" --export-release "%~1" "%~2"
exit /b 0
:exportar_esperando
start "" /wait "%GODOT%" --headless --path "%PROYECTO%" --export-release "%~1" "%~2"
exit /b 0

:buscar
rem Busca el ejecutable de Godot en la carpeta %1 y en su subcarpeta del zip.
if defined GODOT exit /b 0
if exist "%~1\%EJE%_console.exe" set "GODOT=%~1\%EJE%_console.exe" & exit /b 0
if exist "%~1\%EJE%\%EJE%_console.exe" set "GODOT=%~1\%EJE%\%EJE%_console.exe" & exit /b 0
if exist "%~1\%EJE%.exe" set "GODOT=%~1\%EJE%.exe" & exit /b 0
if exist "%~1\%EJE%\%EJE%.exe" set "GODOT=%~1\%EJE%\%EJE%.exe" & exit /b 0
exit /b 0

:sin_plantillas
echo.
echo  ERROR: faltan las plantillas de exportacion de Linux o de Mac de Godot 4.7.2.
echo  Abre el proyecto en Godot y ve a Editor - Manage Export Templates - Download and Install.
goto :error

:no_exporto
echo.
echo  ERROR: Godot no creo el archivo. Mira los mensajes de arriba.

:error
echo.
pause
exit /b 1
