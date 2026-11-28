@echo off
setlocal
pushd "%~dp0"
if not defined IrvineDir set "IrvineDir=C:\Irvine"
where cl.exe >nul 2>&1
if errorlevel 1 goto entorno
if not exist Debug mkdir Debug
ml /nologo /c /coff /Zi /safeseh /I "%IrvineDir%" /FoDebug\monitoreo.obj Proyecto\monitoreo.asm
if errorlevel 1 goto fallo
cl /nologo /c /TC /utf-8 /W4 /Zi /Od /FoDebug\validacion.obj /FdDebug\validacion.pdb Proyecto\validacion.c
if errorlevel 1 goto fallo
link /nologo /subsystem:console /machine:x86 /debug /out:Debug\Monitoreo_U4.exe Debug\monitoreo.obj Debug\validacion.obj /libpath:"%IrvineDir%" Irvine32.lib kernel32.lib user32.lib
if errorlevel 1 goto fallo
echo Compilacion correcta. Ejecuta Ejecutar.cmd.
popd
exit /b 0
:entorno
echo Abre x86 Native Tools Command Prompt for VS 2022 y ejecuta Compilar.cmd.
:fallo
popd
exit /b 1
