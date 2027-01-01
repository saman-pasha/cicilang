#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <setjmp.h>
#include <pthread.h>
#include <signal.h>
void a1(void) { fopen(); }
void a2(void) { fread(); fwrite(); }
void a3(void) { fprintf(); fscanf(); vfprintf(); }
void a4(void) { longjmp(); }
void a5(void) { pthread_create(); signal(); }
void a6(void) { getline(); fgets(); fputs(); putc(); fflush(); freopen(); popen(); }
void a7(void) { setvbuf(); fseek(); ftell(); getc(); ungetc(); puts(); putchar(); }
void a8(void) { memccpy(); mempcpy(); strtok(); strsep(); stpcpy(); strndup(); strnlen(); strcoll(); }
