// (1.6.218) a library function declared again with no prototype, and with its own type by other words
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int putchar();
int abs();
unsigned long strlen(const char *s);
typedef const char *cs;
void *(malloc)(unsigned long), free(void *);
int atoi(cs), (*fp)(cs) = atoi;
char *getenv(const char *restrict name);
int main(void) { putchar('a' + abs(-1)); puts(""); return atoi("0") + (int)strlen("") + (fp("1") - 1); }
