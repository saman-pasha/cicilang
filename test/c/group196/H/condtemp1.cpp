// the temporaries of a condition destroyed where a call beside them throws (1.6.214)
#include <cstdio>
struct T { int k; T(int x) : k(x) {} T(const T &) = delete; ~T() { std::printf("gone %d\n", k); } int get(int n) const { if (n == k) throw n; return k; } };
static int f(int n) { if (T(1).get(n) > 0) std::puts("one"); return n; }
static int g(int n) { int s = 0; while (T(2).get(n) + T(3).get(n) > s) s += 5; for (int i = T(4).get(n); T(5).get(n) > i; T(6).get(n)) i += 9; return s; }
static int h(int n) { switch (T(7).get(n)) { case 7: break; default: break; } do n++; while (T(8).get(n) < 0); return n; }
template <class F> static void t(F q, int n) { try { q(n); std::printf("ok %d\n", n); } catch (int e) { std::printf("caught %d\n", e); } }
int main() { t(f, 0); t(f, 1); for (int i = 2; i < 8; i++) t(g, i); t(h, 7); t(h, 6); t(h, 1); return 0; }
