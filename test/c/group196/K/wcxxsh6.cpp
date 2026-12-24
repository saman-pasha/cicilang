int gv = 1;
int a(int gv) { return gv; }
int f(int gv) {
  auto l = [](int gv) { return gv; };
  int k = 1;
  auto m = [k](int k2) { int k = k2; return k; };
  { int k = 2; (void)k; }
  return l(1) + m(2) + nope + gv;
}
int b(int gv) { { int gv = 2; return gv; } }
struct S { int m; int g(int m) { return m; } };
