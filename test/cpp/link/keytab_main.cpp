// the unit that makes objects of K and defines no key function: it names K's table, `_ZTV1K', and defines none
#include <cstdio>
#include "keytab.h"
int use(K *k) { return k->f(); }
int useP(P *p) { return p->g(); }
int main() { D d; K k; std::printf("%d %d %d %d %d\n", use(&d), use(&k), makeK(), k.v, sameTable(&k)); return 0; }
