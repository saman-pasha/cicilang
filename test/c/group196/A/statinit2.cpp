// ... scalars of each type, a record, a pointer, a function's pointer, and initializers that are no constant expression, made at run time in their order
#include <cstdio>
int n = 3; const int cn = 4; constexpr int kn = 5; volatile int vn = 6;
constexpr int id(int x) { return x; }
constexpr int by(const int &x) { return x; }
constexpr int *addr(int &x) { return &x; }
constexpr int bump(int &x) { return ++x; }
constexpr int thrower(int x) { if (x > 2) throw 1; return x; }
constexpr int runcall(int x);
int side() { std::puts("side"); return 1; }
constexpr int comma(int a, int b) { return a + b; }
int a1 = id(n), a2 = id(cn), a3 = id(kn), a4 = id(vn), a5 = by(n), a6 = by(cn);
int a8 = bump(n); int a9 = by(n) + n;
int b1 = comma(side(), 2);
struct W { int v; constexpr W(int x) : v(x * 2) {} constexpr operator int() const { return v + 1; } ~W() = default; };
int b2 = W(4); int b3 = W(5).v; W b4 = W(6); int b5 = b4.v;
struct D { int v; D(int x) : v(x) { std::puts("D"); } ~D() { std::puts("~D"); } };
int b6 = D(3).v;
int b7 = [] { return 4; }();
int b8 = [] { static int k = 5; return k; }();
double e1 = id(3) / 2.0; float e2 = id(1) * 0.1f; long double e3 = id(2) * 1.5L;
unsigned char e4 = id(200) + id(20);
bool e5 = id(0) || id(3); char e6 = 'a' + id(1);
enum E { P, Q, R }; constexpr E en(int x) { return static_cast<E>(x); } E e7 = en(2);
enum class S : short { X = 4 }; constexpr S sn() { return S::X; } S e8 = sn();
int (*e9)(int) = [](int x) { return x + 1; };
constexpr int (*fpick(bool b))(int) { return b ? id : fpick(!b); }
int (*g1)(int) = fpick(true);
const char *g2 = [] { return "lam"; }();
int g3 = sizeof(id(3)) + id(2);
int runcall2(int x) { return x; }
int g4 = id(runcall2(8));
int g5 = __builtin_popcount(id(255));
const char g6arr[] = "hello"; char g7 = g6arr[id(1)];
int g8 = id(5) ? n : 2;
const double dd = id(3) * 0.5; double g9 = dd * id(2);
int main() {
  std::printf("%d %d %d %d %d %d\n", a1, a2, a3, a4, a5, a6);
  std::printf("%d %d %d\n", a8, a9, n);
  std::printf("%d %d %d %d %d %d %d %d\n", b1, b2, b3, b4.v, b5, b6, b7, b8);
  std::printf("%g %g %Lg %d %d %c %d %d %d\n", e1, e2, e3, e4, e5, e6, e7, (int)e8, e9(4));
  std::printf("%d %s %d %d %d %c %d %g %g\n", g1(3), g2, g3, g4, g5, g7, g8, dd, g9);
}
