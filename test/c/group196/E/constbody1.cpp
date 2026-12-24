struct R { int &p; constexpr R(int &q) : p(q) { p += 1; } constexpr R(const R &o) : p(o.p) { p += 100; } constexpr ~R() { p *= 2; } constexpr int v() const { return p; } };
constexpr R get(int &q) { return R(q); }
constexpr int f1(int n) { int x = n; for (get(x); n < 5; ++n) x += 1; return x; }
constexpr int f2(int n) { int x = n; for (; n < 5; get(x), ++n) x += 1; return x; }
constexpr int f3(int n) { int x = n; for (; n < 5; ++n, get(x)) x += 1; return x; }
constexpr int f4(int n) { int x = n; for (; n < 5; get(x)) ++n; return x; }
constexpr int f7(int n) { int x = n;  R(x).v(); return x; }
constexpr int f8(int n) { int x = n;  int y = R(x).v(); return x + y; }
constexpr int f9(int n) { int x = n; while (R(x).v() < 20) ++n; return x + n; }
static_assert(f1(3) == 10);
static_assert(f2(3) == 24);
static_assert(f3(3) == 24);
static_assert(f4(3) == 18);
static_assert(f7(3) == 8);
static_assert(f8(3) == 12);
static_assert(f9(3) == 48);
constexpr int h1(int n) { int i, s = 0; for (i = 0; i < n; i++) s += i; return s; }
constexpr int h2(int n) { int i = 0, s = 0, j = 0; for (i = 2, j = 1; i < n; i++, ++j) s += i * j; return s; }
constexpr int h3(int n) { int s = 0; for (s += 3; n > 0; --n) s++; return s; }
static_assert(h1(5) == 10); static_assert(h2(5) == 20); static_assert(h3(5) == 8);
constexpr int k1(int n) { int s = 0; do { if (n % 2) continue; s += n; } while (n-- > 0); return s; }
constexpr int k2(int n) { int s = 0; while (true) { if (s > n) break; s += 3; } return s; }
constexpr int k3(int n) { int a[4] = {}; for (int i = 0, j = 3; i < j; ++i, --j) { a[i] = n + j; a[j] = i; } return a[0] * 1000 + a[1] * 100 + a[2] * 10 + a[3]; }
constexpr int k4(const char *s) { int n = 0; while (*s++) n++; return n; }
constexpr int k5(int n) { int r = 0; switch (n) { case 1: r = 1; [[fallthrough]]; case 2: r += 2; break; case 3: { r = 7; break; } default: return -1; } return r; }
constexpr int k6(int n) { struct L { int v; constexpr int up() { return ++v; } } l{n}; l.up(); l.up(), l.up(); return l.v; }
constexpr int k7(int n) { int x = n, *p = &x; *p += 2; (*p)++; int &r = *p; r <<= 1; return x; }
constexpr int k8(int n) { auto f = [&](int k) { n += k; return n; }; f(1); f(2); return f(3); }
constexpr int k9(int n) { return n <= 1 ? 1 : n * k9(n - 1); }
constexpr unsigned ka(unsigned h) { for (char c : "abc") h = (h ^ c) * 16777619u; return h; }
constexpr long kb(int n) { long a = 0, b = 1; for (; n; --n) { long t = a + b; a = b; b = t; } return a; }
constexpr double kc(double x) { double r = 1; for (int i = 0; i < 20; ++i) r = (r + x / r) / 2; return r; }
static_assert(k1(5) == 6); static_assert(k2(7) == 9); static_assert(k3(1) == 4310); static_assert(k4("hello") == 5); static_assert(k5(1) == 3 && k5(3) == 7 && k5(9) == -1);
static_assert(k6(1) == 4); static_assert(k7(3) == 12); static_assert(k8(1) == 7); static_assert(k9(10) == 3628800); static_assert(ka(2166136261u) != 0); static_assert(kb(50) == 12586269025L); static_assert(kc(4) == 2.0);
