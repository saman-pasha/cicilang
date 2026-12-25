// ... of a local's, handed out of its function
#include <stdio.h>
struct arena { char buf[64]; int used; };
static char *put2(struct arena *a, int n) { return a->buf + n; }
static char *out(void) { struct arena a = {0}; return put2(&a, 1); }
int main(void) { printf("%d\n", out()[0]); return 0; }
