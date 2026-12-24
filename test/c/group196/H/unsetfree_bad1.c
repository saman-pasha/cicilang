/* a plain pointer never given a value, freed or read: is it taken? */
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv) { char *p; if (argc > 5) p = malloc(4); free(p); (void)argv; puts("x"); return 0; }
