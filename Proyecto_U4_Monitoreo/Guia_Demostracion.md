# Guía de demostración

Alumnos: Medina González Cristian Roberto - 23170234; Villalba Rodríguez Kevin Eliazar - 23170369; Leon Fernandez Alexis Javier - 23171137.  
Docente: Ing. José Luis Medina Jiménez. Horario: 10:00 - 11:00.

## Recorrido

1. Mostrar sensor.ini y lecturas.csv en la raíz de la USB. Explicar que representan la configuración y las mediciones de un sensor simulado.
2. Retirar la memoria, iniciar el programa y observar la espera en gris claro.
3. Conectar la memoria. Sin tocar el teclado, observar detección en cian, lectura en blanco sobre azul y temperaturas en verde claro, siempre en el mismo renglón.
4. Esperar la finalización y abrir resultados.csv. Comparar sitio, consecutivos y temperaturas con la entrada.
5. Dejar la memoria conectada: el mensaje final permanece y la sesión no se repite.
6. Abrir lecturas.csv en Bloc de notas, cambiar una temperatura y guardar. Cerrar el editor y cualquier aplicación que tenga abierto resultados.csv. Retirar la memoria, esperar al menos tres segundos y reconectar. Debe procesar el valor nuevo sin recompilar.
7. Para probar el error, renombrar lecturas.csv como lecturas_respaldo.csv, retirar y reconectar. Debe mostrarse Error al abrir lecturas.csv en rojo. Retirar la memoria y observar la espera. Restaurar el nombre original antes de la siguiente prueba.

No retirar la memoria mientras el programa esté escribiendo. Para repetir el ejemplo original, copiar otra vez los dos archivos de la carpeta USB.

## Explicación para tres integrantes

- Cristian: objetivo, preparación de la memoria y detección con GetLogicalDrives. Explicar nuevas = actual AND NOT anterior y por qué una conexión produce una sola sesión.
- Kevin: programación híbrida. Mostrar las declaraciones PROTO e INVOKE en MASM y __stdcall en C. Explicar cómo LeerTemperaturas recibe un buffer y su longitud y devuelve la cantidad en EAX.
- Alexis: consola, archivos y pruebas. Explicar Gotoxy, SetTextColor, limpieza de la fila, comprobación de bytes y resultados.tmp. Comparar el CSV de entrada y el de salida y presentar las conclusiones.

## Puntos del código

En monitoreo.asm: CicloEspera detecta unidades nuevas, LeerPerfil identifica la configuración, ProcesarSesion lee y guarda, MostrarEstado limpia y actualiza la fila 3.

En validacion.c: ValidarPerfil devuelve el intervalo o cero; LeerTemperaturas devuelve la cantidad de lecturas o -1. El texto del decimal se conserva para que lo mostrado y lo guardado coincidan exactamente.

## Capturas recomendadas

Guardar una imagen de espera, detección, lectura, una temperatura, finalización y error. Capturar solo la ventana del programa para evitar incluir otros documentos personales. Las imágenes deben provenir de ejecuciones reales.
