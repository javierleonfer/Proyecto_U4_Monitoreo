# Estación de monitoreo (simulado con USB)

## Portada
Tecnológico Nacional de México, Campus Culiacán.
Lenguajes de Interfaz - Unidad 4.
Alumnos:
Medina González Cristian Roberto - 23170234
Villalba Rodríguez Kevin Eliazar - 23170369
Leon Fernandez Alexis Javier - 23171137
Docente: Ing. José Luis Medina Jiménez.
Horario: 10:00 - 11:00.
Fecha: 27 de noviembre de 2026.

## Objetivo y funcionamiento
Construir una estación que detecte la conexión de una memoria USB, lea temperaturas simuladas desde un CSV y guarde el resultado en la misma unidad. MASM x86 controla el flujo, la consola y los archivos de Windows. C valida la configuración y las lecturas. No se conecta un sensor físico: la memoria contiene los datos de la simulación.

Al iniciar se registra la máscara de unidades existentes. Cada 500 ms se consulta de nuevo y se buscan bits recién activados. Una unidad nueva con sensor.ini válido inicia una sesión: detectar, abrir, validar, mostrar una temperatura por intervalo y guardar. El programa mantiene el estado final o el error hasta que se retira la unidad; después vuelve a esperar.

## Implementación
GetLogicalDrives devuelve una máscara donde A corresponde al bit 0. La operación actual AND NOT anterior obtiene las letras nuevas. BSF encuentra una letra y BTR quita ese bit de los candidatos. La letra se coloca en las rutas de sensor.ini, lecturas.csv y resultados.csv. No se supone que la memoria siempre sea D:. Esta API detecta unidades lógicas; no acredita por sí sola que el dispositivo sea USB.

LeerPerfil obtiene SITIO e INTERVALO_MS mediante GetPrivateProfileStringA y llama a ValidarPerfil en C. ProcesarSesion pasa a LeerTemperaturas el buffer, el número real de bytes, el destino y la capacidad. C devuelve en EAX la cantidad de lecturas o -1. PROTO STDCALL y __stdcall coinciden: los argumentos se pasan por la pila y la función llamada los retira. C conserva EBX, ESI, EDI y EBP; EAX, ECX, EDX y banderas pueden cambiar.

El parser comprueba el encabezado temperatura_c y cada fila antes de mostrar o guardar datos. Admite signo opcional y punto decimal, conserva el texto original y termina cada lectura con cero. Rechaza columnas adicionales, valores vacíos como única entrada, texto no numérico y límites excedidos. Se permiten renglones vacíos después del encabezado y espacios externos. La lectura se limita a los bytes entregados por ReadFile.

MostrarEstado utiliza Gotoxy en columna 0, fila 3, limpia 78 posiciones y escribe el nuevo mensaje con SetTextColor. Así un texto corto no deja restos del anterior. Se usa gris claro sobre negro para espera, cian para detección, blanco sobre azul para apertura, verde claro para lecturas y finalización y rojo claro para errores. La apertura y detección permanecen 1.5 segundos para poder observarlas.

Se comprueba la apertura y cada lectura, y se cierra el archivo de entrada. Se construye un CSV con sitio, número y temperatura, usando el mismo texto mostrado. La salida se escribe en resultados.tmp y se comprueban WriteFile, los bytes escritos y CloseHandle. MoveFileExA reemplaza resultados.csv solo después del éxito. Ante error se muestra rojo y no se inicia otra sesión hasta el retiro. Un temporal puede permanecer tras un fallo; no se garantiza recuperación ante cualquier corte de energía.

Límites de esta implementación: entrada de hasta 8192 bytes, de 1 a 128 temperaturas y máximo 15 caracteres por valor. SITIO acepta de 1 a 40 caracteres sencillos, sin comas ni comillas; INTERVALO_MS admite enteros de 1 a 60000. Un perfil ausente o inválido se ignora. Se atiende una sesión a la vez; para procesar otra unidad, conectarla cuando el programa esté esperando.

Detección - Proyecto/monitoreo.asm
```
INVOKE GetLogicalDrives
mov ebx,mascaraPrev
not ebx
and ebx,eax
mov mascaraPrev,eax
mov nuevas,ebx
```

Llamada híbrida - Proyecto/monitoreo.asm
```
INVOKE LeerTemperaturas, ADDR bufEntrada, totalLeido, \
       ADDR lecturas, MAX_LECTURAS
cmp eax,0
jle FormatoInvalido
```

Función llamada - Proyecto/validacion.c
```
int __stdcall LeerTemperaturas(const char *entrada,
    unsigned longitud, char *salida, unsigned capacidad)
```

## Pruebas y evidencias
Las comprobaciones automáticas ejecutaron el código compilado, no una simulación alternativa de la lógica. Las pruebas locales usaron una carpeta con letra asignada mediante SUBST y se identifican por separado. La prueba física usó KINGSTON (D:) con inserción y retiro realizados por el usuario. El registro de estados contiene texto, atributo de color y tiempos leídos del buffer real de consola. La sesión manual del depurador gráfico y la publicación en GitHub no se han comprobado.

| Prueba | Esperado | Obtenido |
| --- | --- | --- |
| Conexión física válida | Inicio automático; estados y colores correctos | Comprobado: detección, apertura, cinco lecturas y finalización. |
| Concordancia de resultados | Entrada, consola y salida con mismos valores y orden | Comprobado: 24.6, 24.8, 25.1, 25.4 y 25.0; sitio Tanque_A y números 1 a 5. |
| USB permanece conectada | Una sesión; mensaje final estable | Comprobado: el estado final permaneció hasta el retiro; no se repitieron lecturas. |
| Reconexión con valor distinto | Procesar el nuevo valor sin recompilar | Comprobado: primera lectura 31.7 y resultados actualizados. |
| Archivo de entrada faltante | Error rojo; al retirar vuelve a esperar | Comprobado: error al abrir en rojo y regreso a espera tras retiro. |

33 comprobaciones de C y 12 de integración local pasaron. Consultar Tabla_Pruebas.md y los archivos de evidencias.

## Comparación de archivos
Entrada: USB/lecturas.csv. Salida: resultados.csv. Ambos contienen 24.6, 24.8, 25.1, 25.4 y 25.0 en ese orden. La salida agrega Tanque_A y los consecutivos 1 a 5. La reconexión modificada se conserva en evidencias/resultados_usb_modificado.csv cuando se completa.

## Conclusiones
La prueba mostró que detectar una unidad requiere comparar consultas sucesivas, no asumir una letra fija. Separar la validación en C dejó el control del dispositivo y la consola en MASM, y obligó a mantener compatibles los parámetros y el valor devuelto. La comparación del CSV, los textos de consola y la salida permitió comprobar el orden y los valores. Se resolvió el riesgo de truncar entradas grandes y se protegió el resultado anterior mediante una escritura temporal verificada.

## Fuentes
Consigna: Proyecto Unidad 4 Lenguajes de Interfaz.pdf proporcionado por el docente. Referencias técnicas consultadas el 27 de noviembre de 2026.
- GetLogicalDrives: https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-getlogicaldrives
- GetPrivateProfileStringA: https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-getprivateprofilestringa
- __stdcall: https://learn.microsoft.com/en-us/cpp/cpp/stdcall?view=msvc-170

## Incidencia observada
Incidencia física: una sesión posterior mostró Error al escribir resultados.csv en rojo. resultados.tmp contenía las cinco filas completas y el destino conservó el archivo previo editado externamente. Un archivo abierto por otra aplicación puede impedir el reemplazo, pero no se capturó el código de error de Windows y esa causa no se confirma. En ese intento lecturas.csv seguía empezando con 24.6; por ello no se contó como prueba correcta de reconexión con 31.7. Después de copiar el CSV de entrada correcto y repetir la conexión con los archivos cerrados, la sesión terminó y guardó 31.7 correctamente, sin cambiar ni recompilar el programa.
