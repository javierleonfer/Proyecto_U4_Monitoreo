// Alumnos:
// Medina González Cristian Roberto - 23170234
// Villalba Rodríguez Kevin Eliazar - 23170369
// Leon Fernandez Alexis Javier - 23171137
// Docente: Ing. José Luis Medina Jiménez
// Horario: 10:00 - 11:00
// Lenguajes de Interfaz - Proyecto Unidad 4
// Comprobaciones de las funciones de validación.
#include <stdio.h>
#include <string.h>
unsigned __stdcall ValidarPerfil(const char *, const char *);
int __stdcall LeerTemperaturas(const char *, unsigned, char *, unsigned);
static int casos=0,fallos=0;
static void comprobar(const char *nombre,int correcto) {
    ++casos; printf("%02d | %s | %s\n",casos,nombre,correcto?"OK":"FALLO");
    if(!correcto)++fallos;
}
static void csv(const char *nombre,const char *texto,int esperado) {
    unsigned char salida[2050]; int n; memset(salida,0xA5,sizeof salida);
    n=LeerTemperaturas(texto,(unsigned)strlen(texto),(char *)salida+1,128);
    comprobar(nombre,n==esperado && salida[0]==0xA5 && salida[2049]==0xA5);
}
int main(void) {
    char out[2048],grande[8194]; unsigned i,p;
    comprobar("Perfil normal",ValidarPerfil("Tanque_A","2000")==2000);
    comprobar("Intervalo minimo",ValidarPerfil("A","1")==1);
    comprobar("Intervalo maximo",ValidarPerfil("A","60000")==60000);
    comprobar("Cero rechazado",!ValidarPerfil("A","0"));
    comprobar("Intervalo excesivo",!ValidarPerfil("A","60001"));
    comprobar("Overflow rechazado",!ValidarPerfil("A","42949672960000"));
    comprobar("Intervalo vacio",!ValidarPerfil("A",""));
    comprobar("Intervalo no numerico",!ValidarPerfil("A","2s"));
    comprobar("Sitio vacio",!ValidarPerfil("","2000"));
    comprobar("Sitio con solo espacios",!ValidarPerfil("  ","2000"));
    comprobar("Coma rechazada en sitio",!ValidarPerfil("Tanque,A","2000"));
    comprobar("Sitio largo rechazado",!ValidarPerfil("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA","2000"));
    csv("CSV normal y orden","temperatura_c\r\n24.6\r\n24.8\r\n25.1\r\n",3);
    comprobar("Textos conservados",LeerTemperaturas("temperatura_c\n-2.50\n+03.0",25,out,128)==2 && !strcmp(out,"-2.50") && !strcmp(out+16,"+03.0"));
    csv("Sin salto final","temperatura_c\n24.6",1);
    csv("BOM UTF-8","\xEF\xBB\xBFtemperatura_c\n24.6",1);
    csv("Espacios y filas vacias","temperatura_c\n\n 24.6 \n\t25\t\n",2);
    csv("Archivo vacio","",-1);
    csv("Solo encabezado","temperatura_c\n",-1);
    csv("Encabezado incorrecto","temperatura\n24.6",-1);
    csv("Columna adicional","temperatura_c\n24.6,5",-1);
    csv("Texto invalido","temperatura_c\ncalor",-1);
    csv("Punto sin fraccion","temperatura_c\n25.",-1);
    csv("Sin parte entera","temperatura_c\n.5",-1);
    csv("Decimal muy largo","temperatura_c\n1234567890123456",-1);
    csv("Signo sin numero","temperatura_c\n-",-1);
    csv("Doble punto","temperatura_c\n24.6.1",-1);
    csv("Valor malo al final","temperatura_c\n24.6\nmal",-1);
    strcpy(grande,"temperatura_c\n");p=(unsigned)strlen(grande);
    for(i=0;i<128;i++){grande[p++]='1';grande[p++]='\n';}grande[p]=0;
    csv("128 filas permitidas",grande,128);
    grande[p++]='2';grande[p++]='\n';grande[p]=0;
    csv("129 filas rechazadas",grande,-1);
    comprobar("Capacidad limitada",LeerTemperaturas("temperatura_c\n1\n2",17,out,1)==-1);
    memset(grande,'x',8193);
    comprobar("Mas de 8192 bytes",LeerTemperaturas(grande,8193,out,128)==-1);
    comprobar("Longitud real sin terminador",LeerTemperaturas("temperatura_c\n1BASURA",15,out,128)==1 && !strcmp(out,"1"));
    printf("TOTAL: %d; FALLOS: %d\n",casos,fallos);return fallos?1:0;
}
