struct A { int a; }; struct A f(void); struct A g(int); struct A h(); struct A *k(void);
int t1(void) { return f.a; }
int t2(void) { return g.a; }
int t3(void) { return h.a; }
int t4(void) { return f.zz; }
int t5(void) { return k->a; }
int t6(struct A (*p)(void)) { return p.a; }
int t7(struct A (*p)(void)) { return p->a; }
int t8(void) { return k.a; }
