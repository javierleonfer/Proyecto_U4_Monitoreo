; Alumnos:
; Medina González Cristian Roberto - 23170234
; Villalba Rodríguez Kevin Eliazar - 23170369
; Leon Fernandez Alexis Javier - 23171137
; Docente: Ing. José Luis Medina Jiménez
; Horario: 10:00 - 11:00
; Lenguajes de Interfaz - Unidad 4
; Proyecto: Estación de monitoreo (simulado con USB)

INCLUDE Irvine32.inc
OPTION casemap:none
GetLogicalDrives PROTO STDCALL
GetPrivateProfileStringA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
MoveFileExA PROTO STDCALL :DWORD,:DWORD,:DWORD
ValidarPerfil PROTO STDCALL :DWORD,:DWORD
LeerTemperaturas PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD

FILA_ESTADO = 3
TAM_ENTRADA = 8192
MAX_LECTURAS = 128
TAM_SALIDA = 16384

.data
titulo BYTE "ESTACION DE MONITOREO - MASM + C",0
msgEspera BYTE "Esperando memoria USB...",0
msgDetect BYTE "USB detectada: ",0
msgLeyendo BYTE "Leyendo archivo...",0
msgFin BYTE "Proceso terminado. Puede retirar la USB.",0
msgErrAbrir BYTE "Error al abrir lecturas.csv",0
msgErrLeer BYTE "Error al leer lecturas.csv o archivo mayor de 8192 bytes.",0
msgErrFormato BYTE "Error: CSV invalido, vacio o con mas de 128 lecturas.",0
msgErrEscr BYTE "Error al escribir resultados.csv",0
msgRetiro BYTE "Error: unidad retirada durante las lecturas.",0
espacios BYTE 78 DUP(' '),0
txtLectura BYTE "Lectura ",0
txtSep BYTE ": ",0
txtGrados BYTE " C",0
txtComa BYTE ",",0
txtSalto BYTE 13,10,0
encabezado BYTE "sitio,numero,temperatura_c",13,10,0
secSensor BYTE "sensor",0
keySitio BYTE "SITIO",0
keyIntervalo BYTE "INTERVALO_MS",0
cadVacia BYTE 0
rutaIni BYTE "?:\sensor.ini",0
rutaCsv BYTE "?:\lecturas.csv",0
rutaRes BYTE "?:\resultados.csv",0
rutaTmp BYTE "?:\resultados.tmp",0
sitio BYTE 64 DUP(0)
textoIntervalo BYTE 32 DUP(0)
lecturas BYTE MAX_LECTURAS*16 DUP(0)
lineaConsola BYTE 128 DUP(0)
bufEntrada BYTE TAM_ENTRADA+1 DUP(0)
bufSalida BYTE TAM_SALIDA DUP(0)
mascaraPrev DWORD 0
nuevas DWORD 0
indiceUnidad DWORD 0
intervalo DWORD 2000
hArchivo DWORD 0
totalLeido DWORD 0
bytesLeidos DWORD 0
bytesAEscribir DWORD 0
bytesEscritos DWORD 0
resultadoOp DWORD 0
posSalida DWORD 0
numLectura DWORD 0
totalLecturas DWORD 0
actualTemp DWORD 0
colorTmp DWORD 0
msgTmp DWORD 0

.code
main PROC
    cld
    mov eax,lightGray
    call SetTextColor
    call Clrscr
    mov dl,0
    mov dh,1
    call Gotoxy
    mov eax,yellow
    call SetTextColor
    mov edx,OFFSET titulo
    call WriteString
    ; Las unidades que ya estaban conectadas no inician una sesión.
Inicializar:
    INVOKE GetLogicalDrives
    test eax,eax
    jnz MascaraInicial
    mov eax,500
    call Delay
    jmp Inicializar
MascaraInicial:
    mov mascaraPrev,eax
Esperar:
    mov eax,lightGray
    mov edx,OFFSET msgEspera
    call MostrarEstado
CicloEspera:
    mov eax,500
    call Delay
    INVOKE GetLogicalDrives
    test eax,eax
    jz CicloEspera
    mov ebx,mascaraPrev
    not ebx
    and ebx,eax                ; Unidades presentes ahora, pero no antes.
    mov mascaraPrev,eax
    mov nuevas,ebx
RevisarNuevas:
    mov ebx,nuevas
    bsf ecx,ebx
    jz CicloEspera
    btr ebx,ecx
    mov nuevas,ebx
    mov indiceUnidad,ecx
    add cl,'A'
    mov rutaIni,cl
    mov rutaCsv,cl
    mov rutaRes,cl
    mov rutaTmp,cl
    mov eax,1000              ; Damos tiempo a Windows para montar la unidad.
    call Delay
    call LeerPerfil
    test eax,eax
    jz RevisarNuevas           ; Sin perfil válido, seguimos esperando.
    mov edi,OFFSET lineaConsola
    mov esi,OFFSET msgDetect
    call CopiarCadena
    mov esi,OFFSET sitio
    call CopiarCadena
    mov eax,cyan
    mov edx,OFFSET lineaConsola
    call MostrarEstado
    mov eax,1500
    call Delay
    call ProcesarSesion
EsperarRetiro:
    mov eax,500
    call Delay
    INVOKE GetLogicalDrives
    test eax,eax
    jz EsperarRetiro
    mov ecx,indiceUnidad
    bt eax,ecx
    jc EsperarRetiro           ; No repetimos la sesión mientras siga conectada.
    mov mascaraPrev,eax
    jmp Esperar
main ENDP

; Lee el perfil de la unidad elegida. EAX=1 si es válido, 0 si se ignora.
; Conserva EBX, ECX, EDX, ESI y EDI. C devuelve el intervalo en EAX.
LeerPerfil PROC USES ebx ecx edx esi edi
    INVOKE GetPrivateProfileStringA, ADDR secSensor, ADDR keySitio, ADDR cadVacia, ADDR sitio, SIZEOF sitio, ADDR rutaIni
    test eax,eax
    jz SinPerfil
    cmp eax,SIZEOF sitio-1
    jae SinPerfil
    INVOKE GetPrivateProfileStringA, ADDR secSensor, ADDR keyIntervalo, ADDR cadVacia, ADDR textoIntervalo, SIZEOF textoIntervalo, ADDR rutaIni
    cmp eax,SIZEOF textoIntervalo-1
    jae SinPerfil
    INVOKE ValidarPerfil, ADDR sitio, ADDR textoIntervalo
    test eax,eax
    jz SinPerfil
    mov intervalo,eax
    mov eax,1
    ret
SinPerfil:
    xor eax,eax
    ret
LeerPerfil ENDP

; Procesa una conexión. Conserva registros; muestra el resultado en la fila 3.
; Solo genera resultados después de validar todas las filas de entrada.
ProcesarSesion PROC USES eax ebx ecx edx esi edi ebp
    mov eax,white+(blue*16)
    mov edx,OFFSET msgLeyendo
    call MostrarEstado
    mov eax,1500
    call Delay
    INVOKE CreateFile, ADDR rutaCsv, GENERIC_READ, FILE_SHARE_READ, 0, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0
    cmp eax,INVALID_HANDLE_VALUE
    je ErrorAbrir
    mov hArchivo,eax
    mov totalLeido,0
LeerBloque:
    mov ecx,TAM_ENTRADA+1
    sub ecx,totalLeido
    jz ErrorLeer               ; Un byte extra permite detectar archivos grandes.
    mov edx,OFFSET bufEntrada
    add edx,totalLeido
    INVOKE ReadFile, hArchivo, edx, ecx, ADDR bytesLeidos, 0
    test eax,eax
    jz ErrorLeer
    mov eax,bytesLeidos
    test eax,eax
    jz CerrarEntrada
    add totalLeido,eax
    cmp totalLeido,TAM_ENTRADA
    ja ErrorLeer
    jmp LeerBloque
ErrorLeer:
    INVOKE CloseHandle,hArchivo
    mov edx,OFFSET msgErrLeer
    jmp MostrarError
CerrarEntrada:
    INVOKE CloseHandle,hArchivo
    test eax,eax
    jz LecturaFallida
    ; C recibe el número real de bytes; no busca fuera del buffer ni trunca filas.
    INVOKE LeerTemperaturas, ADDR bufEntrada, totalLeido, ADDR lecturas, MAX_LECTURAS
    cmp eax,0
    jle FormatoInvalido
    mov totalLecturas,eax
    mov edi,OFFSET bufSalida
    mov esi,OFFSET encabezado
    call CopiarCadena
    mov posSalida,edi
    mov numLectura,0
SiguienteFila:
    mov eax,numLectura
    cmp eax,totalLecturas
    jae FinFilas
    shl eax,4                 ; Cada lectura ocupa 16 bytes, incluido el cero final.
    add eax,OFFSET lecturas
    mov actualTemp,eax
    INVOKE GetLogicalDrives
    mov ecx,indiceUnidad
    bt eax,ecx
    jnc UnidadRetirada
    inc numLectura
    mov edi,OFFSET lineaConsola
    mov esi,OFFSET txtLectura
    call CopiarCadena
    mov eax,numLectura
    call NumeroACadena
    mov esi,OFFSET txtSep
    call CopiarCadena
    mov esi,actualTemp
    call CopiarCadena
    mov esi,OFFSET txtGrados
    call CopiarCadena
    mov eax,lightGreen
    mov edx,OFFSET lineaConsola
    call MostrarEstado
    ; Guardamos exactamente el mismo texto que acabamos de mostrar.
    ; Máximo: 128 filas de menos de 64 bytes; caben en los 16384 reservados.
    mov edi,posSalida
    mov esi,OFFSET sitio
    call CopiarCadena
    mov esi,OFFSET txtComa
    call CopiarCadena
    mov eax,numLectura
    call NumeroACadena
    mov esi,OFFSET txtComa
    call CopiarCadena
    mov esi,actualTemp
    call CopiarCadena
    mov esi,OFFSET txtSalto
    call CopiarCadena
    mov posSalida,edi
    mov eax,intervalo
    call Delay
    jmp SiguienteFila
FinFilas:
    ; Escribimos primero un temporal para no borrar un resultado anterior si falla.
    INVOKE CreateFile, ADDR rutaTmp, GENERIC_WRITE, 0, 0, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0
    cmp eax,INVALID_HANDLE_VALUE
    je ErrorEscritura
    mov hArchivo,eax
    mov eax,posSalida
    sub eax,OFFSET bufSalida
    mov bytesAEscribir,eax
    INVOKE WriteFile, hArchivo, ADDR bufSalida, bytesAEscribir, ADDR bytesEscritos, 0
    mov resultadoOp,eax
    INVOKE CloseHandle,hArchivo
    test eax,eax
    jz ErrorEscritura
    cmp resultadoOp,0
    je ErrorEscritura
    mov eax,bytesEscritos
    cmp eax,bytesAEscribir
    jne ErrorEscritura
    INVOKE MoveFileExA, ADDR rutaTmp, ADDR rutaRes, 9
    test eax,eax
    jz ErrorEscritura
    mov eax,lightGreen
    mov edx,OFFSET msgFin
    call MostrarEstado
    ret
ErrorAbrir:
    mov edx,OFFSET msgErrAbrir
    jmp MostrarError
LecturaFallida:
    mov edx,OFFSET msgErrLeer
    jmp MostrarError
FormatoInvalido:
    mov edx,OFFSET msgErrFormato
    jmp MostrarError
UnidadRetirada:
    mov edx,OFFSET msgRetiro
    jmp MostrarError
ErrorEscritura:
    mov edx,OFFSET msgErrEscr
MostrarError:
    mov eax,lightRed
    call MostrarEstado
    ret
ProcesarSesion ENDP

; EAX=color y EDX=mensaje. Conserva todos los registros y limpia la fila completa.
MostrarEstado PROC
    pushad
    mov  colorTmp, eax
    mov  msgTmp, edx

    mov  eax, lightGray + (black * 16)
    call SetTextColor
    mov  dl, 0
    mov  dh, FILA_ESTADO
    call Gotoxy
    mov  edx, OFFSET espacios       ; borrar caracteres sobrantes
    call WriteString

    mov  dl, 0
    mov  dh, FILA_ESTADO
    call Gotoxy
    mov  eax, colorTmp
    call SetTextColor
    mov  edx, msgTmp
    call WriteString

    popad
    ret
MostrarEstado ENDP

; ==================================================================
; CopiarCadena: copia la cadena ESI en EDI (sin avanzar sobre el 0)
; Al terminar, EDI apunta al 0 final para seguir concatenando
; ==================================================================
CopiarCadena PROC USES eax
CopiarSig:
    mov  al, [esi]
    cmp  al, 0
    je   CopiarFin
    mov  [edi], al
    inc  esi
    inc  edi
    jmp  CopiarSig
CopiarFin:
    mov  BYTE PTR [edi], 0
    ret
CopiarCadena ENDP

; ==================================================================
; NumeroACadena: escribe EAX en decimal a partir de EDI
; Al terminar, EDI apunta al 0 final
; ==================================================================
NumeroACadena PROC USES ebx ecx edx
    mov  ebx, 10
    mov  ecx, 0
NumDividir:
    mov  edx, 0
    div  ebx                        ; EAX = cociente, EDX = digito
    push edx
    inc  ecx
    cmp  eax, 0
    jne  NumDividir
NumEscribir:
    pop  eax
    add  al, '0'
    mov  [edi], al
    inc  edi
    loop NumEscribir
    mov  BYTE PTR [edi], 0
    ret
NumeroACadena ENDP


END main
