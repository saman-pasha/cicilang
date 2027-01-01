/* a member that holds the field, handed by its address */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct in { own char *t; int n; };
struct S { int k; struct in in; };
static void inner(struct in *i) { free(i->t); i->t = strdup("x"); }
static void hand(struct S *s) { inner(&s->in); }
int main(void) { struct S s = {0}; hand(&s); return s.k; }
