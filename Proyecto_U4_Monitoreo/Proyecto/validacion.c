// Alumnos:
// Medina González Cristian Roberto - 23170234
// Villalba Rodríguez Kevin Eliazar - 23170369
// Leon Fernandez Alexis Javier - 23171137
// Docente: Ing. José Luis Medina Jiménez
// Horario: 10:00 - 11:00
// Lenguajes de Interfaz - Unidad 4
// Proyecto: Estación de monitoreo (simulado con USB)

/* Estas funciones son llamadas desde MASM mediante INVOKE y __stdcall.
   C conserva EBX, ESI, EDI y EBP; EAX devuelve el resultado.
   EAX, ECX, EDX y las banderas pueden cambiar. No hacemos entrada/salida aquí. */

static int espacio(char c) { return c == ' ' || c == '\t'; }

/* Recibe cadenas terminadas en cero. Devuelve 1..60000 ms o 0 si no son válidas.
   Limitamos el sitio a 40 caracteres sencillos para escribirlo sin comillas CSV. */
unsigned __stdcall ValidarPerfil(const char *sitio, const char *texto)
{
    unsigned n = 0, valor = 0, visible = 0;
    if (!sitio || !texto) return 0;
    while (sitio[n]) {
        unsigned char c = (unsigned char)sitio[n++];
        if (n > 40) return 0;
        if (!((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') ||
              (c >= '0' && c <= '9') || c == '_' || c == '-' || c == ' ')) return 0;
        if (c != ' ') visible = 1;
    }
    if (!visible || !*texto) return 0;
    while (*texto) {
        unsigned char c = (unsigned char)*texto++;
        if (c < '0' || c > '9') return 0;
        valor = valor * 10 + (c - '0');
        if (valor > 60000) return 0; /* Se comprueba antes de la siguiente vuelta. */
    }
    return valor;
}

/* Revisa un decimal sin convertirlo a flotante: así conservamos el texto original.
   Acepta signo opcional, dígitos y una parte decimal opcional con punto. */
static int decimal(const char *s, unsigned n)
{
    unsigned i = 0, enteros = 0, fraccion = 0;
    if (!n || n > 15) return 0;
    if (s[i] == '-' || s[i] == '+') ++i;
    while (i < n && s[i] >= '0' && s[i] <= '9') { ++enteros; ++i; }
    if (!enteros) return 0;
    if (i < n && s[i] == '.') {
        ++i;
        while (i < n && s[i] >= '0' && s[i] <= '9') { ++fraccion; ++i; }
        if (!fraccion) return 0;
    }
    return i == n;
}

/* Entrada: bytes leídos, su longitud, salida de capacidad*16 bytes y capacidad.
   Salida: cantidad 1..capacidad o -1 si hay algún error. No añade filas parciales
   al archivo: MASM solo utiliza este buffer cuando el resultado es positivo. */
int __stdcall LeerTemperaturas(const char *entrada, unsigned longitud,
                              char *salida, unsigned capacidad)
{
    const char cabecera[] = "temperatura_c";
    unsigned p = 0, filas = 0, primera = 1;
    if (!entrada || !salida || !longitud || longitud > 8192 || !capacidad || capacidad > 128) return -1;
    /* También aceptamos CSV UTF-8 con marca BOM al inicio. */
    if (longitud >= 3 && (unsigned char)entrada[0] == 239 &&
        (unsigned char)entrada[1] == 187 && (unsigned char)entrada[2] == 191) p = 3;
    while (p < longitud) {
        unsigned inicio = p, fin, n, i;
        while (p < longitud && entrada[p] != '\r' && entrada[p] != '\n') ++p;
        fin = p;
        if (p < longitud && entrada[p] == '\r') ++p;
        if (p < longitud && entrada[p] == '\n') ++p;
        while (inicio < fin && espacio(entrada[inicio])) ++inicio;
        while (fin > inicio && espacio(entrada[fin-1])) --fin;
        n = fin - inicio;
        if (primera) {
            if (n != sizeof(cabecera)-1) return -1;
            for (i = 0; i < n; ++i) if (entrada[inicio+i] != cabecera[i]) return -1;
            primera = 0;
        } else if (n) {
            if (filas == capacidad || !decimal(entrada+inicio,n)) return -1;
            for (i = 0; i < n; ++i) salida[filas*16+i] = entrada[inicio+i];
            salida[filas*16+n] = 0;
            ++filas;
        }
    }
    return filas ? (int)filas : -1;
}
