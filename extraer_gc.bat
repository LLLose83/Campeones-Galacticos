@echo off
setlocal EnableExtensions
REM ==================================================================
REM  extraer_gc.bat - Extraccion de Galactic Champions con JPEXS (FFDec)
REM
REM  Uso (desde cmd, o doble clic = modo "codigo"):
REM    extraer_gc.bat codigo   Fase 0: copia el juego original y exporta
REM                            todos los scripts ActionScript 3 (.as)
REM    extraer_gc.bat copiar   Solo copia el juego original a original\
REM
REM  Los assets (animaciones, sonidos y fuentes) ya no se exportan desde
REM  aqui: los importa la herramienta de Godot
REM  res://tools/asset_import/asset_import.tscn (hito 4), que exporta solo
REM  lo necesario y lo convierte para el juego.
REM
REM  Nunca escribe en la carpeta de Flashpoint: solo lee de ella.
REM ==================================================================

REM --- Rutas: ajustalas si hace falta --------------------------------
set "SRC=C:\Flashpoint\Curations\Working\2238c5fb-8cd2-4976-89c4-0af1fa769f04\content"
set "BASE=C:\GC_Remake"
set "ORIG=%BASE%\original"
set "OUT=%BASE%\extraccion"

REM Si JPEXS esta instalado en otra ruta, escribela aqui, por ejemplo:
REM   set "FFDEC=C:\Herramientas\ffdec\ffdec.bat"
set "FFDEC="

REM --- Localizar JPEXS automaticamente --------------------------------
if not defined FFDEC for %%P in ("%ProgramFiles%\FFDec\ffdec-cli.exe" "%ProgramFiles(x86)%\FFDec\ffdec-cli.exe" "%ProgramFiles%\FFDec\ffdec.bat" "%ProgramFiles(x86)%\FFDec\ffdec.bat") do if not defined FFDEC if exist "%%~P" set "FFDEC=%%~P"
if not defined FFDEC goto :no_ffdec
if not exist "%SRC%\game.swf" goto :no_src

echo JPEXS:   %FFDEC%
echo Origen:  %SRC%
echo Destino: %BASE%
echo.

set "MODE=%~1"
if "%MODE%"=="" set "MODE=codigo"
if /i "%MODE%"=="codigo" goto :modo_codigo
if /i "%MODE%"=="copiar" goto :modo_copiar
if /i "%MODE%"=="assets" goto :modo_assets
echo [ERROR] Modo desconocido: %MODE%   Usa: codigo  o  copiar
goto :fin

REM ==================================================================
:modo_codigo
call :copiar_original || goto :fin
echo [2/2] Exportando scripts AS3 de cada SWF...
if not exist "%OUT%" mkdir "%OUT%"
for %%F in ("%ORIG%\*.swf") do call :scripts_uno "%%~fF" "%OUT%\codigo\%%~nF"
for %%F in ("%ORIG%\aliens\*.swf") do call :scripts_uno "%%~fF" "%OUT%\codigo\aliens\%%~nF"
echo.
echo Listo. Scripts en: %OUT%\codigo
echo Registro de JPEXS: %OUT%\log_codigo.txt
goto :fin

:scripts_uno
echo    - %~nx1
call "%FFDEC%" -onerror ignore -format script:as -export script "%~2" "%~1" >> "%OUT%\log_codigo.txt" 2>&1
exit /b 0

REM ==================================================================
:modo_copiar
call :copiar_original || goto :fin
echo Listo. Juego original en: %ORIG%
goto :fin

REM ==================================================================
:modo_assets
echo El modo "assets" ya no existe (hito 4).
echo Los assets se importan desde Godot: abre
echo   res://tools/asset_import/asset_import.tscn
echo y pulsa F6. Exporta solo lo necesario y lo convierte para el juego.
goto :fin

REM ==================================================================
:copiar_original
echo [1/2] Copiando el juego original a %ORIG% ...
robocopy "%SRC%" "%ORIG%" /E /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 (
    echo [ERROR] Fallo la copia del original.
    exit /b 1
)
exit /b 0

:no_ffdec
echo [ERROR] No encuentro JPEXS ^(ffdec-cli.exe o ffdec.bat^).
echo         Instalalo o escribe su ruta en la variable FFDEC de este archivo.
goto :fin

:no_src
echo [ERROR] No encuentro game.swf en: %SRC%
echo         Revisa la variable SRC de este archivo.
goto :fin

:fin
echo.
pause
endlocal
exit /b
