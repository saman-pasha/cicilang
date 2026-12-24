// the temporaries of a condition, a loop's part and a switch's value are destroyed where an exception leaves too, each flagged where it is built (1.6.214; [except.ctor]/2)
#include <cstdio>
struct T { int k; T(int a) : k(a) { printf("T%d ", k); } T(const T &o) : k(o.k) { printf("c%d ", k); } ~T() { printf("~%d ", k); } };
static int f(const T &a) { if (a.k > 7) throw a.k; return a.k; }
static int two(const T &a, const T &b) { if (b.k > 7) throw b.k; return a.k - b.k; }
static int bv(T a, const T &b) { if (a.k > 7) throw a.k; return a.k - b.k; }
template<class F> static void t(F g) { try { g(); printf("ok\n"); } catch (int e) { printf("caught %d\n", e); } }
namespace ce { struct T { int k; constexpr T(int a) : k(a) {} constexpr ~T() { k = -1; } }; constexpr int g(const T &a) { return a.k; }
  constexpr int f(int n) { int i = 0; while (g(T(i)) < n) i++; if (g(T(i)) == n) i += 100; for (int j = 0; g(T(j)) < 2; j++) i++; return i; } static_assert(f(3) == 105); }
int main() {
  for (int k = 7; k < 9; k++) {
    t([k] { if (f(T(k))) printf("in "); });
    t([k] { if (0 && f(T(k))) printf("in "); else printf("else "); });
    t([k] { if (k > 7 || two(T(1), T(k))) printf("in "); });
    t([k] { int i = 6; while (f(T(i)) < k) i++; printf("i%d ", i); });
    t([k] { for (int i = k - 1; two(T(i), T(i + 1)) < 0 && i < 7; f(T(i++))) printf("b "); });
    t([k] { int i = 5; do i++; while (two(T(1), T(i)) && i < k); });
    t([k] { switch (two(T(k), T(k))) { case 0: printf("zero "); } });
    t([k] { T x(k); if (bv(x, T(2))) printf("in "); });
    t([k] { int n = f(T(k)) ? two(T(3), T(k)) : 0; printf("n%d ", n); });
  }
  printf("%d\n", ce::f(4)); return 0; }
