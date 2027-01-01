extern "C" int printf(const char *, ...);
constexpr int &pick(int &a, int &b, bool c) { return c ? a : b; } constexpr int &id(int &a) { return a; } struct P { int x, y; constexpr int &ry() { return y; } constexpr P &me() { return *this; } constexpr P &add(int k) { x += k; return *this; } }; constexpr int &fst(P &p) { return p.x; } constexpr int &el(int (&a)[3], int i) { return a[i]; } constexpr P &pp(P &p) { return p; }
constexpr int f1(int x, int y) { int &q = pick(x, y, true); q = q + 11; return x * 100 + y; }
constexpr int f2(int x, int y) { int &q = pick(x, y, false); q = q + 11; return x * 100 + y; }
constexpr int f3(int x) { int &q = id(x); q++; return x; }
constexpr int f4(int x) { id(x) = 9; return x; }
constexpr int f5(int x) { id(x) += 9; ++id(x); return x; }
constexpr int f6(int x) { P p{x, 2}; int &q = fst(p); q = 7; p.ry() = 5; return p.x * 10 + p.y; }
constexpr int f7(int x) { int a[3] = {1, x, 3}; int &q = el(a, 1); q *= 2; el(a, 2) = 8; return a[1] * 10 + a[2]; }
constexpr int f8(int x) { P p{x, 2}; P &q = pp(p); q.x = 4; pp(p).y = 6; p.me().add(3).add(4); return p.x * 10 + p.y; }
constexpr int f9(int x, int y) { int &q = x > y ? x : y; q = 50; return x * 100 + y; }
constexpr int f10(int x, int y) { int &q = (x++, y); q = 50; int &r = ++x; r += 2; return x * 100 + y; }
constexpr int f11(int x) { const int &q = id(x); x = 5; return q; }
constexpr int f12(int x) { auto l = [&x](int k) -> int & { x += k; return x; }; l(2) = 30; int &r = l(1); r++; return x; }
constexpr int f13(int x, int y) { for (int i = 0; i < 3; i++) { int &q = pick(x, y, i & 1); q += i + 1; } return x * 100 + y; }
constexpr int f14(int x) { { int &q = pick(x, x, x & 1); q = q + 11; } return x; }
#define T(n, ...) { constexpr int r = f##n(__VA_ARGS__); int q = f##n(__VA_ARGS__); printf("%d: %d %d%s\n", n, r, q, r == q ? "" : " !!"); }
int main() { T(1, 1, 2) T(2, 1, 2) T(3, 1) T(4, 1) T(5, 1) T(6, 1) T(7, 1) T(8, 1) T(9, 1, 2) T(10, 1, 2) T(11, 1) T(12, 1) T(13, 1, 2) T(14, 1) return 0; }
