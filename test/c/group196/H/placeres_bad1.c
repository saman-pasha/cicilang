// ... read after the object's free
#include <stdio.h>
#include <stdlib.h>
struct arena { char buf[64]; int used; };
static char *put2(struct arena *a, int n) { return a->buf + n; }
int main(void) { struct arena *a = malloc(sizeof *a); if (!a) return 1; a->used = 0; char *q = put2(a, 3); free(a); q[0] = 2; printf("%d\n", q[0]); return 0; }
