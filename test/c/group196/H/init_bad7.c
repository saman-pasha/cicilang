/* ... the second field that it frees */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
struct T { own char *a; own char *c; };
static void clear(struct T *s) { free(s->a); s->a = NULL; free(s->c); s->c = NULL; }
int main(void) { struct T s; s.a = strdup("a"); clear(&s); return 0; }
