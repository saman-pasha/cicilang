extern "C" int printf(const char *, ...); int n, at; void tick(int v, const char *k) { if (++n == at) { printf("!%s%d ", k, v); throw v; } }
struct T { int v; T() : v(++n + 100) { tick(v, "d"); } T(int x) : v(x) { tick(v, "i"); } T(const T &o) : v(o.v) { tick(v, "c"); } T(T &&o) : v(o.v) { o.v = 0; tick(v, "m"); } T &operator=(const T &o) { v = o.v; tick(v, "="); return *this; } ~T() { printf("~%d ", v); } int sum() const { return v; } };
struct C0 { T m0[2]; int sum() const { return 0 + m0[0].sum() + m0[1].sum(); } };
struct C1 { T m0; T m1[3]; C0 m2 = {{51}}; int sum() const { return 0 + m0.sum() + m1[0].sum() + m1[1].sum() + m1[2].sum() + m2.sum(); } };
struct C2 { C0 m0 = {{58}}; C1 m1[3] = {{40, {37}, {{T(57)}}}, {T(10), {6}}}; int sum() const { return 0 + m0.sum() + m1[0].sum() + m1[1].sum() + m1[2].sum(); } C2() : m0{{30}}, m1{{T(35), {42}}, {56, {43, 9, T(42)}}, {15, {T(47), T(44)}}} { tick(1, "b"); } C2(int x) : m0{{25, T(49)}} { } };
struct C3 { int m0 = 9; C0 m1; int sum() const { return 0 + m0 + m1.sum(); } };
int f0() { int r = 0; { C0 *p = new C0{{T(22)}}; r += p->sum(); delete p; } return r; }
int f1() { int r = 0; { const C0 &x = C0{{T(39)}}; auto f = [x] { return x.sum(); }; r += f(); } return r; }
int f2() { int r = 0; { C1 x{T(58), {T(2), 38}, {{10}}}; C1 y(x); r += y.sum(); C1 z(static_cast<C1 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f3() { int r = 0; { C1 x{43, {23, 44, T(60)}}; C1 y(x); r += y.sum(); C1 z(static_cast<C1 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f4() { int r = 0; { C2 *p = new C2[2](); r += p[1].sum(); delete[] p; } return r; }
int f5() { int r = 0; { const C2 &x = C2(3); auto f = [x] { return x.sum(); }; r += f(); } return r; }
int f6() { int r = 0; { C3 x{2}; r += x.sum(); } return r; }
int f7() { int r = 0; { C3 x{4, {{T(21), T(38)}}}; r += x.sum(); } return r; }
int main() { int (*fs[])() = {f0, f1, f2, f3, f4, f5, f6, f7}; int q = 0; for (auto f : fs) { printf("\n#%d ", q++); int tot = 0; { n = 0; at = 0; int r = f(); tot = n; printf("[%d %d]", r, n); } for (int k = 1; k <= tot && k < 12; k++) { n = 0; at = k; try { int r = f(); printf("(%d)", r); } catch (int e) { printf("e%d ", e); } printf("| "); } } printf("\n"); return 0; }
