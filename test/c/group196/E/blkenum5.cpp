// ... pointers and references in functions (1.6.219)
extern "C" int printf(const char *, ...); constexpr int g = 3;
int f1() { constexpr const int &lr = g; constexpr int k = 2; const int &nr = k; enum { C = lr, D = k }; return C * 10 + D; }
int f2() { constexpr const int &lr = g; int k = 2; int &nr = k; enum { C = lr, D = 7 }; return C * 10 + D; }
int f3() { constexpr const int &lr = g; int k = 2; const int &nr = k; enum { C = lr, D = 7 }; return C * 10 + D; }
int f4() { constexpr const int &lr = g; const int &nr = 5; enum { C = lr, D = 7 }; return C * 10 + D; }
int f5() { constexpr const int &lr = g; const int nr = 5; enum { C = lr, D = 7 }; return C * 10 + D; }
int f6() { constexpr const int &lr = g; int k = 2; int nr = 5; enum { C = lr, D = 7 }; return C * 10 + D; }
int f7() { constexpr const int *lr = &g; int k = 2; int nr = 5; enum { C = *lr, D = 7 }; return C * 10 + D; }
int f8() { constexpr const int *lr = &g; int k = 2; int &nr = k; enum { C = *lr, D = 7 }; return C * 10 + D; }
int main() { printf("%d %d %d %d %d %d %d %d\n", f1(), f2(), f3(), f4(), f5(), f6(), f7(), f8()); }
