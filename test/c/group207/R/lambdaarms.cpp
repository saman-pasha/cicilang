extern "C" int printf(const char *, ...);
struct nul { int k; constexpr explicit nul(int x) : k(x) {} };
constexpr nul nullo{1};
struct O { bool h; int v; O(nul) : h(false), v(0) {} O(int x) : h(true), v(x) {} };
auto g(int x) { return x > 2 ? O(x) : nullo; }
struct M { auto m(int x) { if (x == 9) return x ? O(x) : nullo; return x > 2 ? (x > 5 ? O(x) : O(1)) : nullo; } };
int main() { auto f = [](int x) { if (x < 0) return O(5); return x > 2 ? O(x * 2) : nullo; }; M m;
  printf("%d %d %d\n", f(1).h + 2 * f(3).h + 4 * f(-1).h, g(1).h + 2 * g(4).h, m.m(1).h + 2 * m.m(3).v + 100 * m.m(9).v); }
