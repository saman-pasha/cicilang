/* a copy read after a wrapper of a releaser */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static void fr(char **p) { free(*p); *p = NULL; } static void fr2(char **p) { fr(p); }
int main(void) { char *p = strdup("a"); if (!p) return 1; char *q = p; fr2(&p); puts(q); return 0; }
