struct S; struct D { int a; };
int f1(struct S *p, int i) { int k = ({ int z = undecl1; undecl2; z; }); return k; }
int f2(struct S *p, int i) { int k = ({ p->z; 3; }); i = ({ int q = *p; q + undecl3; }); return ({ p->y; }); }
void f3(struct S *p, int i) { (struct S) i; (void) ({ struct S s; i; }); f3(p, ({ p->q; })); return *p; }
int f4(struct D *d) { int k = ({ d->b; }); return ({ int m; m = d->c; for (;;) { m = d->e; break; } m; }) + k; }
int main(void) { return 0; }
