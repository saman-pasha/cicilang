extern "C" int printf(const char *, ...); int n, at; void tick(int v, const char *k) { if (++n == at) { printf("!%s%d ", k, v); throw v; } }
struct T { int v; T() : v(++n + 100) { tick(v, "d"); } T(int x) : v(x) { tick(v, "i"); } T(const T &o) : v(o.v) { tick(v, "c"); } T(T &&o) : v(o.v) { o.v = 0; tick(v, "m"); } T &operator=(const T &o) { v = o.v; tick(v, "="); return *this; } ~T() { printf("~%d ", v); } int sum() const { return v; } };
struct C0 { T m0; T m1[3] = {T(57), T(13)}; int sum() const { return 0 + m0.sum() + m1[0].sum() + m1[1].sum() + m1[2].sum(); } };
struct C1 { T m0[2] = {33, 52}; C0 m1; C0 m2; int sum() const { return 0 + m0[0].sum() + m0[1].sum() + m1.sum() + m2.sum(); } };
struct C2 { C1 m0[2] = {{{37, 18}, {T(39)}}, {{31, 7}, {13, {T(35), T(51), 35}}}}; int sum() const { return 0 + m0[0].sum() + m0[1].sum(); } C2() : m0{{{60, 26}, {53}, {T(26), {25, T(9)}}}} { tick(1, "b"); } C2(int x) : m0{{{28, 35}, {58, {T(10), 40, 52}}, {33, {53, T(36), 1}}}, {{T(40), 31}, {T(54)}}} { T l(x); } C2(const C2 &) = default; };
int f0() { int r = 0; { C0 x{11, {51, 9, T(7)}}; C0 y(x); r += y.sum(); C0 z(static_cast<C0 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f1() { int r = 0; { auto f = []() -> C0 { C0 x{T(6), {T(60), T(47), 26}}; if (n > 1000) return {T(6), {T(60), T(47), 26}}; return x; }; r += f().sum(); } return r; }
int f2() { int r = 0; { C1 x{{T(60)}, {T(52)}}; C1 y(x); r += y.sum(); C1 z(static_cast<C1 &&>(x)); r += z.sum() + x.sum(); } return r; }
int f3() { int r = 0; { auto f = []() -> C1 { C1 x{{50, T(34)}, {6, {5}}, {T(11), {15, T(56), 60}}}; if (n > 1000) return {{50, T(34)}, {6, {5}}, {T(11), {15, T(56), 60}}}; return x; }; r += f().sum(); } return r; }
int f4() { int r = 0; { C2 x = C2(8); r += x.sum(); } return r; }
int f5() { int r = 0; { C2 x = C2(); r += x.sum(); } return r; }
int main() { int (*fs[])() = {f0, f1, f2, f3, f4, f5}; int q = 0; for (auto f : fs) { printf("\n#%d ", q++); int tot = 0; { n = 0; at = 0; int r = f(); tot = n; printf("[%d %d]", r, n); } for (int k = 1; k <= tot && k < 12; k++) { n = 0; at = k; try { int r = f(); printf("(%d)", r); } catch (int e) { printf("e%d ", e); } printf("| "); } } printf("\n"); return 0; }
