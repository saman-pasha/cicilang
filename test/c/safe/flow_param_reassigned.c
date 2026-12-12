/* a parameter given another parameter's value stores that one's borrow, which is no flow of its own (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void f(char *s, char *t, char **out) { s = t; *out = s; }
int main(void) { char a[4] = "a", b[4] = "b"; char *o; f(a, b, &o); puts(o); return 0; }
