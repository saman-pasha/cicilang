// ... over constexpr references, pointers, arrays and records, several of a name (1.6.219)
extern "C" int printf(const char *, ...); constexpr int g = 3; struct P { int x, y; };
struct S { int f1() { constexpr const int &lr = g; constexpr int k = 2; const int &nr = k; enum { C = lr, D = k }; return C * 10 + D; }
int f2() { constexpr const int &lr = g; constexpr int k = 2; const int &nr = k; enum { C = lr, D = k }; return C * 10 + D + nr; }
int f3() { constexpr const int &lr = g; constexpr int k = 2; int nr = k; enum { C = lr, D = k }; return C * 10 + D + nr; }
int f4() { constexpr const int &lr = g; constexpr int k = 2; int nr = k; enum { C = lr, D = k }; return C + nr; }
int f5() { constexpr int a[2] = {4, 5}; constexpr P p{6, 7}; return 0; } int f6() { constexpr int a[2] = {4, 5}; constexpr P p{6, 7}; enum { C = a[1], D = p.y, E = p.x + a[0] }; return C * 100 + D * 10 + E; } };
int f7() { constexpr const int &lr = g; constexpr int k = 2; int nr = k; enum { C = lr, D = k }; return C + nr; }
int main() { S s; printf("%d %d %d %d %d %d\n", s.f1(), s.f2(), s.f3(), s.f4(), s.f6(), f7()); }
