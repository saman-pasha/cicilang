/* a local that two parameters may give is no flow of one: its store through an out-parameter (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void pick(char *s, char *t, char **out, int c) { char *p = s; if (c) p = t; *out = p; }
int main(int c, char **v) { (void)v; char a[4] = "a", b[4] = "b"; char *o; pick(a, b, &o, c); puts(o); return 0; }
