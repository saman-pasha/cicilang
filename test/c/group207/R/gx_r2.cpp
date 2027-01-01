extern "C" int printf(const char *, ...);
constexpr int f1(int x) { int a[3] = {}; int i = 0; a[i++] += x; a[i++] = 2; return i * 100 + a[0] * 10 + a[1]; }
constexpr int f2(int x, int y) { (x > y ? x : y) = 9; return x * 100 + y; }
constexpr int f3(int x, int y) { (x++, y) += 9; return x * 100 + y; }
constexpr int f4(int x) { ++ ++x; (x += 3) *= 2; (x = 4) += 1; return x; }
constexpr int f5(int x) { int a[3] = {1, 2, 3}; int *p = a; *p++ = x; *p++ += 5; *--p = (p - a) + 7; return a[0] * 100 + a[1] * 10 + a[2]; }
constexpr int f6(int x) { int a[4] = {1, 2, 3, 4}; int i = 0; int r = a[i++] * 10 + a[i++]; a[i] = i++; return r * 100 + a[2] * 10 + i; }
constexpr int f7(int x) { int a[3] = {}; for (int i = 0; i < 3;) a[i++] = x + i; return a[0] * 100 + a[1] * 10 + a[2]; }
constexpr int cnt(int &n) { return n++; } constexpr int f8(int x) { int n = 0, a[4] = {}; a[cnt(n)] += x; a[cnt(n)]++; --a[cnt(n)]; a[cnt(n)] = 4; return n * 10000 + a[0] * 1000 + a[1] * 100 + a[2] * 10 + a[3]; }
struct P { int x, y; }; constexpr int f9(int x) { P p[2] = {{1, 2}, {3, 4}}; int i = 0; p[i++].y += x; (x ? p[0] : p[1]).x = 8; P &q = (i == 1 ? p[1] : p[0]); q.y = 6; return p[0].x * 1000 + p[0].y * 100 + p[1].x * 10 + p[1].y; }
constexpr int f10(int x) { int y = (x ? x : x)++; int z = -(x > 100 ? x : y)--; return x * 100 + y * 10 + z; }
constexpr int f11(int x) { bool b = true; int a = 3, c = 4; (b ? a : c) <<= 2; int &p = b ? a : c; p += 1; int &q = (x++, c); ++q; return a * 100 + c * 10 + x; }
constexpr int f12(int x) { int a = 1; int &r = (a = 5); r = r + x; int &s = (a += 2); s *= 2; int &t = --a; t--; return a; }
#define T(n, ...) { constexpr int r = f##n(__VA_ARGS__); int q = f##n(__VA_ARGS__); printf("%d: %d %d%s\n", n, r, q, r == q ? "" : " !!"); }
int main() { T(1, 1) T(2, 1, 2) T(3, 1, 2) T(4, 1) T(5, 1) T(6, 1) T(7, 1) T(8, 1) T(9, 1) T(10, 1) T(11, 1) T(12, 1) return 0; }
