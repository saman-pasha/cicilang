struct S { int *p; S(int); S(const S &); ~S(); int k; void nc(); };
struct Q { int a; };
void tr(S &); void tq(Q &); void ti(int &);
void f1(const S &r) { tr(r); }
void f2(const Q &r) { tq(r); }
void f3(const int &r) { ti(r); }
void f4() { const S s(1); tr(s); }
void f5() { const Q q = {1}; tq(q); }
void f6(const S *p) { tr(*p); }
struct H { S s; Q q; int i; void g() const { tr(s); tq(q); ti(i); } };
void f7(const H &h) { tr(h.s); tq(h.q); ti(h.i); }
const S &mk(); void f8() { tr(mk()); S &x = mk(); (void)x; }
struct D : S { D(); void z() const { tr(*this); } };
void f9(const D &d) { tr(d); }
void fa(S s) { tr(s); D d; tr(d); }
