/* a pointer to a function that has the name of a function */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void fill(struct S *s) { free(s->a); s->a = strdup("x"); }
static int show(struct S *s) { return s->k; }
static void by(struct S *s, void (*show)(struct S *)) { show(s); }
int main(void) { struct S s = {0}; by(&s, fill); return show(&s); }
