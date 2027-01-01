/* getline's buffer through an out-parameter is new memory to give back, whatever the result (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { char *line = NULL; size_t n = 0; int k = 0; while (getline(&line, &n, stdin) != -1) k++; printf("%d\n", k); return 0; }
