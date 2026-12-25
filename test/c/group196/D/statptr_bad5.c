#include <stdlib.h>
struct ent { int k; }; static struct ent tab[3];
struct ent *look(int k) { struct ent *p; for (p = tab; p < tab + 3; p++) if (p->k == k) return p; return NULL; }
int main(void) { struct ent *e = look(0); free(e); return 0; }
