extern "C" int printf(const char *, ...);
template <class F> struct H { F f; int run() { return f(2); } }; template <auto F> int z() { return F(1); }
int main() { static int n = 1; H h{[](int k) { return n += k; }}; printf("%d %d\n", h.run(), (int)sizeof h); printf("%d\n", z<[](int k) { return n * k; }>()); decltype([] { return n; }) e; printf("%d\n", e()); return 0; }
