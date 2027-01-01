/* a member of a parameter's object stored in a global */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct S { const char *p; }; static const char *g; static void setg(const struct S *s) { g = s->p; }
static void f(void) { char b[4] = "abc"; struct S s = {b}; setg(&s); } int main(void) { f(); puts(g); return 0; }
