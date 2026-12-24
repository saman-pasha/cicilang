/* a flow's flow into a global */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static void skip(const char *s, const char **e) { while (*s == 32) s++; *e = s; } static void word(const char *s, const char **out) { const char *e; skip(s, &e); *out = e; }
static const char *g; int main(void) { { char b[8] = "  ab"; word(b, &g); } printf("%s\n", g); return 0; }
