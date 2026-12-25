extern "C" int printf(const char *, ...);
struct S { int v; S(int k) : v(k) {} int w() const { return v; } };
struct L { int v; constexpr L(int k) : v(k) {} constexpr int w() const { return v * 2; } int n() const { return v * 3; } };
int nc(int k) { return k + 1; }
int gl = 7;
constexpr const int &r(const S &s) { return s.v; }
constexpr int a1(int k) { return k ? nc(k) : 1; }
constexpr int a2(int k) { if (k > 100) throw k; return k; }
constexpr int a3(const int *p) { return *p; }
constexpr int a4(int k) { L l(k); return l.w(); }
constexpr int a5(int k) { int s = 0; for (int i = 0; i < k; i++) s += i; return s; }
constexpr int a6(int k) { switch (k) { case 1: return 10; default: return nc(k); } }
constexpr void a7(int &x) { x = 5; }
constexpr int a8(bool b) { return b ? 1 : gl; }
constexpr int a9() { int k = 0; while (true) { if (++k > 5) break; } return k; }
constexpr int b1(int k) { constexpr int q = 4; const int z = 3; return k * q + z; }
constexpr int b2() { auto f = [](int k) { return k + 1; }; return f(2); }
template <class T> constexpr T b3(T t) { L s(1); return t + s.v; }
template <class T> constexpr int b4(T t) { return nc(t); }
constexpr int b5(int k) { return k < 0 ? throw 1 : k; }
constexpr int b6(int n) { return n < 2 ? n : b6(n - 1) + b6(n - 2); }
constexpr int *b7() { return &gl; }
constexpr int b8(int k) { return sizeof(S) + sizeof(nc(k)); }
struct M { int x = 3; constexpr M() {} constexpr M(int k) : x(k ? nc(k) : 0) {} constexpr int g(int k) { return x += k; } static constexpr int s(int k) { return k ? gl : 0; } };
static_assert(a4(3) == 6 && a5(4) == 6 && a9() == 6 && b1(2) == 11 && b2() == 3 && b6(10) == 55 && a1(0) == 1 && a8(true) == 1 && a2(3) == 3 && b5(4) == 4);
static_assert(M().g(4) == 7 && M(0).x == 0 && M::s(0) == 0);
int main() { S s(4); int y = 0; a7(y); M m(2);
  printf("%d %d %d %d %d %d %d %d %d %d\n", r(s), a1(2), a3(&y), a6(1), a6(2), a8(false), b3(4), b4(5), *b7(), m.g(1)); printf("%d %d\n", b8(1), M::s(1)); return 0; }
