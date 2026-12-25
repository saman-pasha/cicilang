// (1.6.218) a library header's functions declared again with other types, and with no prototype
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
int getenv(int);
int abs(char *);
static int atol(int);
char *strlen(int);
int printf(char *, ...);
void *calloc(unsigned, unsigned);
int read(int, char *, int);
