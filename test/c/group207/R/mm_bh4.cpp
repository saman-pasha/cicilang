struct S { int s; };
int f(int *, int); int f(...);
struct M { int f(int *, int); int f(int, ...); static int g(int *); static int g(...); };
struct K { K(int *, int); K(int, ...); };
int h(...);
void t(M m) {
  f({1, 2});
  f(1, {1, 2});
  m.f(1, {1, 2});
  M::g({1, 2});
  K k(1, {1, 2});
  h({1, 2});
  h(1, {1});
  h({});
}
