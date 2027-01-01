// AN ENUMERATOR BY ITS ENUMERATION'S PATH where two namespaces declare both names: `n2::Mode::Fast' was n1's, with no word.
extern "C" int printf(const char*,...);
namespace n1 { enum Mode { Fast = 1, Slow = 2 }; enum class K { a = 5, b }; }
namespace n2 { enum Mode { Slow = 20, Fast = 10 }; enum class K { b = 50, a }; int f() { return Mode::Fast + (int)K::a; } }
int main(){ int x = n2::Mode::Fast; const int y = n2::Mode::Fast; int z = 1 + n2::Mode::Fast; char c[n2::Mode::Fast]; n2::Mode m = n2::Mode::Fast;
 printf("%d %d %d %d %d\n", x, y, z, (int)sizeof c, (int)m);
 printf("%d %d %d\n", (int)n2::K::a, (int)n1::K::a, n2::f()); printf("%d %d\n", (int)n2::Mode::Fast, (int)n2::Fast);
 switch (x) { case n2::Mode::Fast: printf("ok\n"); }
 return 0; }
