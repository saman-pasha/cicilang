extern "C" int printf(const char *, ...);
namespace n { enum n { t = 11 }; } int E(n::n) { return 1; } int F(int x) { return x * 2; } int K = 7;
template <class T> int tp(T v) { enum class E { a = 3 }; return (int) E(v) + (int) E::a; }
struct M { int m() { enum E { q = 6 }; return E(n::t) + q; } int E(int) { return 100; } int o() { return E(1); } };
int main() { int r = 0;
  { enum class E { t = 5 }; r += (int) E(n::t); { auto E = [](int x) { return x + 1000; }; r += E(3); } r += (int) E(7) + (int) E{8}; }
  r += E(n::t); { enum F : short { z = 2 }; F f = F(9); r += f + F(3) + z; } r += F(5);
  { enum K { w = 4 }; r += K(2) + w; } r += K; { int E = 4; r += E; } { enum E { c }; E e = E(1); r += e + sizeof(E(2)); }
  auto l = [&](int v) { enum class F { u = 1 }; return (int) F(v) + (int) F::u; }; r += l(20);
  printf("%d %d %d %d\n", r, tp(4), M().m(), M().o()); }
