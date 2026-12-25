struct P3 { int a, b; };
int mul(int x, int y, int w) { return x * y * w; }
template <class T> int g(T t) { auto [a, b] = t; return mul(a, b); }
template <class T> int h(T t) { auto &[a, ...b] = t; if (sizeof...(b) == 7) return mul(b...); return (b + ...); }
template <class T> int k(T t) { auto [...b] = t; for (int i = 0; i < 1; i++) mul(b...); auto l = [&] { return mul(b...); }; return 0; }
