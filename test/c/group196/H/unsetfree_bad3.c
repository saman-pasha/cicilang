#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int c, char **v) { char *p; switch (c) { case 1: p = strdup("a"); break; case 2: puts("two"); } free(p); return 0; }
