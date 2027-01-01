/* what a local pointer into static storage is not: one that a function writes through its address, and new memory on one road */
#include <stdlib.h>
struct ent { int k; }; static struct ent tab[3]; void look2(struct ent **q);
struct ent *viaaddr(int k) { struct ent *p = tab; if (k) look2(&p); return p; }
int main(void) { struct ent *e = viaaddr(1); return e->k; }
