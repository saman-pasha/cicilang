struct S { int a; S *n; }; enum E { e1 };
int g1(int *t) { return t->nolen(); }
int g2(int t) { return t.nolen(); }
int g3(int *t) { return t.nolen(); }
int g4(S *t) { return t.nolen(); }
int g6(S t) { return t.nolen(1); }
int g7(S t) { return t.n->nolen() + t.n.a + t->a; }
int g8(E e) { return e.f() + e1.g(); }
int g9(int **t) { return (*t)->f(1) + t[0]->a + t->a; }
int ga(double d) { return d.f() + (1.5).g() + d->h(); }
int gb(S t) { return t.a.f() + t.a() + t.n(); }
int gc(int (*fp)(int)) { return fp.x + fp->y + fp.z() + (*fp).w; }
