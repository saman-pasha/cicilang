// ... in functions, loops, lambdas and local classes (1.6.219)
extern "C" int printf(const char *, ...);
int f1() { constexpr int k = 2; enum { A1 = k, A2 = A1 + k, A3 }; return A1 * 100 + A2 * 10 + A3; }
int f2() { constexpr int k = 2; enum { B1 = k } b = B1; switch (b) { case B1: return b; } return 9; }
int f3() { const int k = 2; { enum { C1 = k }; int a[C1]; return sizeof(a); } }
int f4() { constexpr int k = 2; struct L { enum { D1 = k, D2 = D1 * 3 }; int g() { return D2; } }; return L().g() * 10 + L::D1; }
int f5() { constexpr int k = 2; typedef enum { F1 = k } FT; FT x = F1; return x; }
int f6() { constexpr int k = 2; int s = 0; for (int i = 0; i < 2; i++) { enum { G1 = k + 1 }; s += G1; } return s; }
int f7() { constexpr int k = 2; return [] { enum { H1 = k * 4 }; return (int)H1; }(); }
int main() { printf("%d %d %d %d %d %d %d\n", f1(), f2(), f3(), f4(), f5(), f6(), f7()); }
