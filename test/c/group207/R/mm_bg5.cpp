struct S { int s; }; struct B { int b; };
int f(S, ...); int f(int *, int); template <class T> int f(T *, S);
struct M { int f(S, ...); int f(int *, int); static int g(S, ...); static int g(int *, int); int h(S, ...); template <class T> int h(T *, int); };
struct K { K(S, ...); K(int *, int); };
void t(M m, B b, int i) {
  f(b, 1);
  f(i, 1);
  m.f(b, 1);
  M::g(i, 1);
  m.h(b, 1);
  K k(b, 1);
  K l(i, 1);
}
