/* a store through a pointer member, read in the object after the source's end */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct T { const char *s; }; struct P { struct T *cur; const char *src; }; static void set(struct P *p, const char *s) { p->cur->s = s; }
int main(void) { struct T t = {0}; struct P p = {&t, 0}; { char b[4] = "abc"; set(&p, b); } printf("%s\n", t.s); return 0; }
