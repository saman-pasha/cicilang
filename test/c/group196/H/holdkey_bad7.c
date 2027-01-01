/* a loop that a break leaves frees not every element */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int argc, char **argv) { (void)argv; char *a = strdup("a"), *b = strdup("b"); char *v[2]; v[0] = a; v[1] = b; for (int k = 0; k < 1; k++) for (int i = 0; i < 2; i++) { free(v[i]); if (argc > 0) break; } return 0; }
