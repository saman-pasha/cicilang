struct A { int v; int g(); };
int t(int a) {
  auto l = [] { return zz; };
  auto m = [&] { return a + yy(); };
  A x;
  auto n = [&] { return x.w; };
  auto o = [&] { return x.h(1); };
  auto p = [&](int k) { if (k) return k; return qq; };
  auto q = [] { return A::zip(); };
  auto r = [&] { return *a; };
  A::zip();
  x.A::zap();
  auto s = [a] { a = 1; };
  auto u = [x] { x.v = 1; };
  auto w = [=] { a++; };
  auto y = [=]() mutable { a++; };
  return 0;
}
