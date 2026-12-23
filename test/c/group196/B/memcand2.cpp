// ... over const members, references, a class with constructors, a call of its own class (1.6.196)
struct U { int x; };
struct C { C(int, int); };
struct S { void k(int); void u(U u); void o(int a,
    int *b); void cu(const U &u); void c(C c); void v(int, ...); void e(U *u); void g(int) const; void g(double) const; void h(char *); void h(int *) const; void f() { k("b"); u(1); } };
void w1(const S &s) { s.g("a"); }
void w2() { S s; int i = 0; s.o(1, i); }
void w3() { S s; s.cu(3); }
void w4() { S s; s.c(3); }
void w5() { S s; s.v(); }
void w6() { S s; U u; s.e(u); }
void w7(S *s, double *d) { s->h(d); }
void w8(S *s, int *d) { s->k(d); }
void w9(S *s, U u) { s->k(u); }
void w10(S *s) { int k = 1; s->k(s); s->k(1, 2); }
