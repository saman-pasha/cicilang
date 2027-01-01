struct B { int b; }; struct D : B { int d; };
struct C1 { operator const char *() const; };
struct C2 { operator const char *() const; operator bool() const; };
struct C5 { operator char *(); };
struct S { S(int); };
struct M { int n(void *); int o(int *); int p(B &); int q(S &); int r(D *); int s(int); int t(const S &, int); static int u(int *); };
void t(C1 a, C2 b, const C5 e, M m, B bb, const B cb, int *pi, const int *pci, B *pb) {
  m.n(a);
  m.n(b);
  m.n(e);
  m.n(pci);
  m.o(3);
  m.o(a);
  m.p(cb);
  m.p(3);
  m.q(3);
  m.r(pb);
  m.s(pi);
  m.s(a);
  m.t(pi, 1);
  M::u(3);
  M::u(a);
}
