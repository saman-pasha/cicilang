/* STRTOK_R'S TOKEN READ AFTER THE STRING THAT HOLDS IT IS FREED (1.6.83) */
#include <stdlib.h>
#include <string.h>
int main(void) { char *m = malloc(8); if (!m) return 1; strcpy(m, "a,b"); char *save; char *t = strtok_r(m, ",", &save); free(m); return *t; }
