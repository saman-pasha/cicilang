/* a local pointer that another one gives static storage: a member's address, a conditional */
#include <stdio.h>
struct ent { int k; const char *name; }; static struct ent tab[] = { { 1, "one" }, { 2, "two" }, { 3, "three" } };
int *mem(int i) { struct ent *q = tab + i; int *p = &q->k; return p; }
struct ent *cnd(int i) { struct ent *q = tab, *p = i ? q + 1 : tab; return p; }
struct ent *el(int i) { struct ent *q = tab, *p; p = &q[i]; return p; }
int main(void) { int *k = mem(2); struct ent *c = cnd(0), *e = el(1); printf("%d %d %s\n", *k, c->k, e->name); return 0; }
