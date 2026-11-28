@echo off
pushd "%~dp0"
if not exist Debug\Monitoreo_U4.exe goto falta
Debug\Monitoreo_U4.exe
popd
exit /b 0
:falta
echo Primero compila el proyecto.
pause
popd
exit /b 1
