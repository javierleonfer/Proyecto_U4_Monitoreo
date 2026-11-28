@echo off
setlocal
pushd "%~dp0.."
where cl.exe >nul 2>&1
if errorlevel 1 goto entorno
if not exist Pruebas\salida mkdir Pruebas\salida
cl /nologo /TC /utf-8 /W4 /FoPruebas\salida\ /FePruebas\salida\pruebas.exe Pruebas\validacion_test.c Proyecto\validacion.c
if errorlevel 1 goto fallo
Pruebas\salida\pruebas.exe
set "resultado=%errorlevel%"
popd
exit /b %resultado%
:entorno
echo Abre x86 Native Tools Command Prompt for VS 2022.
:fallo
popd
exit /b 1
