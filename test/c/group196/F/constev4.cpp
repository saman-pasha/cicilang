int ext(); extern const int xt;
int h(const int a) { constexpr int x = a + 1; return x; }



int h5(const int a) { static_assert(a > 0); int z[2]; switch (z[0]) { case a: return 1; } return 0; }
constexpr int sqq(int x) { return x * x; }
int ff(int a) { constexpr int x = sqq(a); return x; }
int g(int a) { int b = a; constexpr int x = sqq(b); return x; }
int hh(const int a) { constexpr int x = a + 1; return x; }
