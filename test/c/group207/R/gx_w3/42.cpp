struct C; C *f(); C &g(); extern C e; struct K { C *m(); static C *s; };
int h(K &k) { return
 f()->x
 + g().x
 + e.x
 + k.m()->x
 + K::s->x
 + k.s->x
 + ((C *)0)->x
 ; }
struct C { int x; };
int main() { }
