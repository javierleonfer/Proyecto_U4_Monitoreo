# Tabla de pruebas

Alumnos: Medina González Cristian Roberto - 23170234; Villalba Rodríguez Kevin Eliazar - 23170369; Leon Fernandez Alexis Javier - 23171137
Docente: Ing. José Luis Medina Jiménez | Horario: 10:00 - 11:00

Fecha: 27 de noviembre de 2026.

## Memoria USB física

| Prueba | Esperado | Obtenido |
| --- | --- | --- |
| Conexión física válida | Inicio automático; estados y colores correctos | Comprobado: detección, apertura, cinco lecturas y finalización. |
| Concordancia de resultados | Entrada, consola y salida con mismos valores y orden | Comprobado: 24.6, 24.8, 25.1, 25.4 y 25.0; sitio Tanque_A y números 1 a 5. |
| USB permanece conectada | Una sesión; mensaje final estable | Comprobado: el estado final permaneció hasta el retiro; no se repitieron lecturas. |
| Reconexión con valor distinto | Procesar el nuevo valor sin recompilar | Comprobado: primera lectura 31.7 y resultados actualizados. |
| Archivo de entrada faltante | Error rojo; al retirar vuelve a esperar | Comprobado: error al abrir en rojo y regreso a espera tras retiro. |

## Integración con unidad local de prueba

Estas 12 comprobaciones usan una unidad SUBST, no una memoria USB física.

| Prueba | Esperado | Obtenido |
| --- | --- | --- |
| Espera | Gris sobre negro en fila 3 | Esperando memoria USB...; atributo 7 |
| Unidad sin perfil | Ignorar y seguir esperando | Esperando memoria USB... |
| Deteccion automatica | Cian; sin tecla | USB detectada: Tanque_A; atributo 3 |
| Lectura visible | Blanco sobre azul | Leyendo archivo...; atributo 31 |
| Lecturas y CSV | Cinco valores en orden; verde; mismo renglon | Cinco textos y filas coinciden; atributo 10 |
| Una sesion por conexion | No repetir ni reescribir | Estado y fecha del archivo sin cambios durante 2 s |
| Retiro | Volver a esperar | Esperando memoria USB... |
| Reconexion modificada | Procesar 31.7 sin recompilar | 31.7; resultado anterior reemplazado |
| Entrada ausente | Error rojo hasta retiro | Error al abrir lecturas.csv; atributo 12 |
| CSV invalido | Error y resultado anterior intacto | Rechazado; archivo anterior conservado |
| CSV excesivo | Rechazar; no truncar | 8193 bytes rechazados; resultado anterior intacto |
| Escritura bloqueada | Error rojo y resultado anterior intacto | Error comprobado con directorio resultados.tmp |

## Funciones C

Se ejecutaron 33 casos de configuración y CSV. Todos pasaron; el registro completo está en evidencias/validacion_c.txt. Incluyen formato, negativos, signos, BOM, saltos de línea, 128/129 lecturas, tamaño excesivo, capacidad de salida y preservación de bytes externos al buffer.

## Alcance
Las comprobaciones automáticas ejecutaron el código compilado, no una simulación alternativa de la lógica. Las pruebas locales usaron una carpeta con letra asignada mediante SUBST y se identifican por separado. La prueba física usó KINGSTON (D:) con inserción y retiro realizados por el usuario. El registro de estados contiene texto, atributo de color y tiempos leídos del buffer real de consola. La sesión manual del depurador gráfico y la publicación en GitHub no se han comprobado.

## Incidencia observada
Incidencia física: una sesión posterior mostró Error al escribir resultados.csv en rojo. resultados.tmp contenía las cinco filas completas y el destino conservó el archivo previo editado externamente. Un archivo abierto por otra aplicación puede impedir el reemplazo, pero no se capturó el código de error de Windows y esa causa no se confirma. En ese intento lecturas.csv seguía empezando con 24.6; por ello no se contó como prueba correcta de reconexión con 31.7. Después de copiar el CSV de entrada correcto y repetir la conexión con los archivos cerrados, la sesión terminó y guardó 31.7 correctamente, sin cambiar ni recompilar el programa.
