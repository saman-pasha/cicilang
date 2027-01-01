extern "C" int printf(const char *, ...); int n, at; void tick(int v, const char *k) { if (++n == at) { printf("!%s%d ", k, v); throw v; } }
struct T { int v; T() : v(++n + 100) { tick(v, "d"); } T(int x) : v(x) { tick(v, "i"); } T(const T &o) : v(o.v) { tick(v, "c"); } T(T &&o) : v(o.v) { o.v = 0; tick(v, "m"); } T &operator=(const T &o) { v = o.v; tick(v, "="); return *this; } ~T() { printf("~%d ", v); } int sum() const { return v; } };
struct C0 { int m0 = 7; int m1 = 2; T m2; int sum() const { return 0 + m0 + m1 + m2.sum(); } };
struct C1 { C0 m0[3] = {{3, 3, 45}, {6, 6}}; C0 m1 = {1, 5, 9}; T m2[3]; int sum() const { return 0 + m0[0].sum() + m0[1].sum() + m0[2].sum() + m1.sum() + m2[0].sum() + m2[1].sum() + m2[2].sum(); } };
struct C2 { int m0 = 5; C1 m1; int sum() const { return 0 + m0 + m1.sum(); } };
struct C3 { T m0; C0 m1; C1 m2[3]; int sum() const { return 0 + m0.sum() + m1.sum() + m2[0].sum() + m2[1].sum() + m2[2].sum(); } C3() : m0(T(1)) { tick(1, "b"); } C3(int x) : m0(x), m1{8, 4}, m2{{{{7, 9, 59}, {7, 1, T(34)}}, {1, 2}, {22, T(58), 42}}} { T l(x); } };
struct C4 { T m0[3]; C0 m1; int m2 = 6; int sum() const { return 0 + m0[0].sum() + m0[1].sum() + m0[2].sum() + m1.sum() + m2; } C4() : m0{T(3), T(40), 48}, m1{7, 7} { tick(1, "b"); } C4(int x) : m0{4}, m1{3, 4}, m2(6) { } };
int f0() { int r = 0; { auto f = []() -> C0 { C0 x{7, 1}; if (n > 1000) return {7, 1}; return x; }; r += f().sum(); } return r; }
int f1() { int r = 0; { C0 x{1, 5}; C0 y(x); r += y.sum(); C0 z(static_cast<C0 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f2() { int r = 0; { auto f = []() -> C1 { C1 x{{{2, 7, 50}}, {6, 8, T(43)}, {T(13), 1}}; if (n > 1000) return {{{2, 7, 50}}, {6, 8, T(43)}, {T(13), 1}}; return x; }; r += f().sum(); } return r; }
int f3() { int r = 0; { C1 x{{{5, 2}, {7, 2, T(55)}, {1, 6}}, {4, 6}, {4, T(10), 32}}; C1 y(x); r += y.sum(); C1 z(static_cast<C1 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f4() { int r = 0; { C2 *p = new C2{4}; r += p->sum(); delete p; } return r; }
int f5() { int r = 0; { auto f = []() -> C2 { C2 x{5, {{{2, 9}, {6, 7, T(38)}}, {6, 6}}}; if (n > 1000) return {5, {{{2, 9}, {6, 7, T(38)}}, {6, 6}}}; return x; }; r += f().sum(); } return r; }
int f6() { int r = 0; { const C3 &x = C3(); auto f = [x] { return x.sum(); }; r += f(); } return r; }
int f7() { int r = 0; { C3 x(2); C3 y(x); r += y.sum(); C3 z(static_cast<C3 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f8() { int r = 0; { C4 x = C4(5); r += x.sum(); } return r; }
int f9() { int r = 0; { C4 x[2] = {C4(), C4(2)}; r += x[1].sum(); } return r; }
int main() { int (*fs[])() = {f0, f1, f2, f3, f4, f5, f6, f7, f8, f9}; int q = 0; for (auto f : fs) { printf("\n#%d ", q++); int tot = 0; { n = 0; at = 0; int r = f(); tot = n; printf("[%d %d]", r, n); } for (int k = 1; k <= tot && k < 12; k++) { n = 0; at = k; try { int r = f(); printf("(%d)", r); } catch (int e) { printf("e%d ", e); } printf("| "); } } printf("\n"); return 0; }
