int f(int p, double q) {
  int x = 1; const int k = 3; short a[3] = {1, 2, 3};
  auto l1 = [x] { return (int)sizeof(x); };
  auto l2 = [&x] { return (int)sizeof(x) + 1; };
  auto l3 = [x = 2.5] { return (int)sizeof(x); };
  auto l4 = [x, q] { return x + (int)sizeof(q); };
  auto l5 = [p] { decltype(p) z = 2; return z; };
  auto l6 = [x] { return noexcept(x + 1) ? 1 : 0; };
  short b[4] = {1, 2, 3, 4}; auto l10 = [] { return (int)sizeof(b); };
  auto l9 = [&a] { return (int)sizeof(a); };
  return l1() + l2() + l3() + l4() + l5() + l6() + l9() + l10();
}
