// a closure's results are of one type (1.6.214)
struct S { int a; }; enum E { E0 }; short sh();
int f1(int p, int *q, const int *cq) {
  auto l1 = [=] { return; return 1; };
  auto l2 = [=] { return 1; return 1.5; };
  auto l3 = [=] { if (p) return p; return 1; };
  auto l4 = [=] { if (p) return q; return cq; };
  auto l5 = [=] { if (p) return q; return nullptr; };
  auto l6 = [=] { if (p) return S(); return 1; };
  auto l7 = [=] { if (p) return 1; return sh(); };
  auto l8 = [=] { if (p) return E0; return 0; };
  auto l9 = [=](auto x) { if (p) return x; return x; };
  auto m1 = [=]() -> double { if (p) return 1; return 1.5; };
  auto m2 = [=] { auto i = [] { return 1.5; }; if (p) return 1; return 2; };
  auto m3 = [=] { if (p) return "ab"; return "abc"; };
  auto m4 = [=] { if (p) return; return; };
  auto m5 = [=] { if (p) return 1; return; };
  l9(1); l9(2.5);
  return 0;
}
