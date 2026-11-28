# Estación de monitoreo - Unidad 4

Alumnos:\
- Medina González Cristian Roberto - 23170234      10-11 hrs
- Villalba Rodríguez Kevin Eliazar - 23170369      10-11 hrs
- Leon Fernandez Alexis Javier     - 23171137      8-9   hrs

Docente: Ing. José Luis Medina Jiménez  
Materia: Lenguajes de Interfaz

## Qué hace

El programa espera la conexión de una memoria USB con sensor.ini y lecturas.csv en su carpeta principal. Lee la configuración, muestra las temperaturas una por una en el mismo renglón y genera resultados.csv en esa memoria. Al terminar espera a que se retire la unidad para permitir otra sesión.

El programa principal está escrito en MASM x86. Las funciones de validación están escritas en C y se llaman desde ensamblador. El sensor es simulado: los valores vienen del CSV, no de un sensor físico.

## Cómo ejecutarlo

1. Extraer todo el ZIP en una carpeta de la computadora.
2. Copiar sensor.ini y lecturas.csv de la carpeta USB a la raíz de una memoria USB. No copiar la carpeta USB completa: los dos archivos deben quedar directamente en la unidad.
3. Retirar la memoria y abrir Ejecutar.cmd desde la carpeta del proyecto.
4. Cuando aparezca Esperando memoria USB..., conectar la memoria.
5. Esperar a que termine. No hace falta presionar una tecla.
6. Abrir resultados.csv en Bloc de notas y comparar las lecturas. Cerrar el archivo antes de otra sesión, para que ninguna aplicación impida reemplazarlo.
7. Para otra sesión, retirar la memoria y volver a conectarla. Para terminar el programa, cerrar su ventana cuando no esté procesando.

Si se abre el programa con la USB ya conectada, primero hay que retirarla y volverla a conectar. El programa detecta unidades nuevas, no procesa automáticamente las que ya estaban presentes al iniciar.

Para cambiar una medición, editar lecturas.csv, no resultados.csv. La carpeta Prueba_Reconexion contiene una entrada preparada con 31.7 como primer valor. El archivo de salida se vuelve a generar; los cambios manuales hechos en él no son entradas del programa.

## Cómo compilar y depurar

Abrir Monitoreo_U4.sln con Visual Studio 2022. Se necesitan las herramientas de C++ para escritorio, MASM, un SDK de Windows e Irvine32 instalado en C:\Irvine. Si Irvine32 está en otra ubicación, ajustar IrvineDir en el proyecto. Seleccionar Debug y x86, compilar y ejecutar con F5.

También se puede abrir x86 Native Tools Command Prompt for VS 2022 y ejecutar Compilar.cmd. La variable IrvineDir permite indicar otra ubicación de Irvine32. El script genera Debug\Monitoreo_U4.exe.

La compilación y las ejecuciones se verificaron con las herramientas x86 de Visual Studio 2022. La navegación manual por el depurador gráfico no forma parte de esas pruebas.

## Configuración y límites

sensor.ini usa la sección [sensor], SITIO=Tanque_A e INTERVALO_MS=2000. El sitio admite de 1 a 40 caracteres: letras sin acentos, números, espacios, guion y guion bajo. Debe contener al menos un carácter distinto de espacio. El intervalo acepta un entero entre 1 y 60000 milisegundos. Un perfil ausente o inválido se ignora.

lecturas.csv debe empezar con temperatura_c y tener una sola columna. Se aceptan enteros o decimales con punto, signo opcional y hasta 15 caracteres por lectura. Se permiten espacios alrededor del valor, renglones vacíos después del encabezado y archivos UTF-8 con o sin BOM. El límite es 8192 bytes y 128 lecturas. Un archivo inválido se rechaza completo; no se guardan resultados parciales.

La detección usa las letras de unidad de Windows. No certifica el tipo de hardware: una unidad lógica nueva con un perfil válido también puede activar el programa. La demostración física se realiza con una memoria USB.

## Archivos

- Proyecto/monitoreo.asm: control principal, detección, consola y archivos de Windows.
- Proyecto/validacion.c: validación de configuración y lecturas.
- Monitoreo_U4.sln y Proyecto/Monitoreo_U4.vcxproj: solución y proyecto de Visual Studio.
- USB/: archivos de entrada para preparar la memoria.
- resultados.csv: salida obtenida en la primera sesión física con los valores del ejemplo.
- Informe_Proyecto.pdf: funcionamiento, implementación, pruebas y conclusiones.
- Tabla_Pruebas.md y evidencias/: comprobaciones y resultados observados.
- Guia_Demostracion.md: pasos para repetir las pruebas y explicar el programa.
- Debug/: ejecutable y símbolos de depuración; no se incluyen objetos temporales en el ZIP.

Cada sesión correcta reemplaza resultados.csv. El programa escribe primero resultados.tmp, comprueba los bytes y el cierre y después reemplaza el destino. Si falla, informa el error; un temporal puede quedar en la unidad. No se promete recuperación frente a cualquier corte de energía.

## Entrega en GitHub

Subir el código .asm y .c, los archivos de ejemplo, la solución, el README, el reporte y las evidencias a un repositorio accesible. Revisar el enlace antes de entregarlo. No es necesario subir .obj, .ilk, .vs ni otras carpetas temporales. Este paquete no publica ni crea automáticamente un repositorio.
