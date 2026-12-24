struct R { int &p; constexpr R(int &q) : p(q) { p += 1; } constexpr R(const R &o) : p(o.p) { p += 100; } constexpr ~R() { p *= 2; } constexpr int v() const { return p; } };
constexpr R get(int &q) { return R(q); }
constexpr int f1(int n) { int x = n; get(x); return x; }
constexpr int f2(int n) { int x = n; (void)get(x); get(x), get(x); return x; }
constexpr int f3(int n) { int x = n; n > 2 ? get(x) : R(x); return x; }
constexpr int f4(int n) { int x = n; for (get(x); n < 5; get(x), ++n) x += 1; return x; }
constexpr int f5(int n) { int x = n;  switch (get(x).v()) { default: x += 3; } return x; }
constexpr int f6(int n) { int x = n;  { R r(x); } return x; }
constexpr int f7(int n) { int x = n;  R(x).v(); return x; }
constexpr int h() { int x = 1; R *p = new R(get(x)); delete p; int y = static_cast<R>(get(x)).v(); return x * 100 + y; }
static_assert(f1(3) == 8);
static_assert(f2(3) == 38);
static_assert(f3(3) == 8);
static_assert(f4(3) == 46);
static_assert(f5(3) == 11);
static_assert(f6(3) == 8);
static_assert(f7(3) == 8);
static_assert(h() == 1005);
