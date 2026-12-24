/* a wrapper's memory never freed */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int mk(char **o, const char *s) { *o = strdup(s); return *o ? 0 : -1; } static int mk2(char **o) { return mk(o, "x"); }
int main(void) { char *p; if (mk2(&p) == 0) puts(p); return 0; }
