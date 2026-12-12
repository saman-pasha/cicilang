/* asprintf's string through an out-parameter is new memory to give back (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { char *p; asprintf(&p, "%d", 3); puts(p); return 0; }
