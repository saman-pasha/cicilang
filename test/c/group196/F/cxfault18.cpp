struct S { int a; constexpr int f() const { return a; } };
constexpr int ns(const S *p) { return p->a; }
constexpr int x20 = ns(nullptr);
