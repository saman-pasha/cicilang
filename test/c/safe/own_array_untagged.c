#include <stdlib.h>
int main(void) { own struct { own int *slot[2]; } *b = calloc(1, sizeof *b); free(b); return 0; }
