extern "C" int printf(const char *, ...); int n, at; void tick(int v, const char *k) { if (++n == at) { printf("!%s%d ", k, v); throw v; } }
struct T { int v; T() : v(++n + 100) { tick(v, "d"); } T(int x) : v(x) { tick(v, "i"); } T(const T &o) : v(o.v) { tick(v, "c"); } T(T &&o) : v(o.v) { o.v = 0; tick(v, "m"); } T &operator=(const T &o) { v = o.v; tick(v, "="); return *this; } ~T() { printf("~%d ", v); } int sum() const { return v; } };
struct C0 { T m0; int m1 = 5; T m2[2]; int sum() const { return 0 + m0.sum() + m1 + m2[0].sum() + m2[1].sum(); } };
struct C1 { C0 m0[3]; T m1 = 38; T m2[2]; int sum() const { return 0 + m0[0].sum() + m0[1].sum() + m0[2].sum() + m1.sum() + m2[0].sum() + m2[1].sum(); } };
struct C2 { T m0[2]; int m1 = 9; C1 m2[2] = {{{{12, 7}, {T(60), 5}, {T(37), 6, {2, T(37)}}}, 58}, {{{T(4), 4}, {T(58), 4, {35}}}, T(12)}}; int sum() const { return 0 + m0[0].sum() + m0[1].sum() + m1 + m2[0].sum() + m2[1].sum(); } C2() : m0{48}, m1(2), m2{{{{59, 8}}, 19, {T(47), 42}}, {{{17, 2, {33}}}, 5, {11, 45}}} { tick(1, "b"); } C2(int x) : m0{23}, m1(), m2{{{{2, 5}}, T(23)}, {{{25, 1, {49}}}, 25, {46}}} { tick(x, "x"); } C2(const C2 &o) : m1(o.m1) { tick(3, "k"); } };
int f0() { int r = 0; { C0 x{18, 2, {57}}; r += x.sum(); } return r; }
int f1() { int r = 0; { C0 *p = new C0[1](); r += p[0].sum(); delete[] p; } return r; }
int f2() { int r = 0; { const C1 &x = C1{{{T(17), 1, {41, 12}}, {T(55), 9}}, T(54)}; auto f = [x] { return x.sum(); }; r += f(); } return r; }
int f3() { int r = 0; { C1 x{{{25, 9}, {59, 7}}, 36}; C1 y(x); r += y.sum(); C1 z(static_cast<C1 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f4() { int r = 0; { C2 x(2); C2 y(x); r += y.sum(); C2 z(static_cast<C2 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f5() { int r = 0; { C2 *p = new C2[2]{C2(6), C2()}; r += p[1].sum(); delete[] p; } return r; }
int main() { int (*fs[])() = {f0, f1, f2, f3, f4, f5}; int q = 0; for (auto f : fs) { printf("\n#%d ", q++); int tot = 0; { n = 0; at = 0; int r = f(); tot = n; printf("[%d %d]", r, n); } for (int k = 1; k <= tot && k < 12; k++) { n = 0; at = k; try { int r = f(); printf("(%d)", r); } catch (int e) { printf("e%d ", e); } printf("| "); } } printf("\n"); return 0; }
