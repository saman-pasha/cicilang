/* a pointer whose roads hold the two, handed to asprintf by its address: its block is thrown away (1.6.139) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = argc > 5 ? argv[0] : malloc(4);
    if (asprintf(&p, "%d", argc) < 0) return 1;
    free(p);
    return 0;
}
