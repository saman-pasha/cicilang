struct P { int x; long y; }; P mk(); P gp;
auto [a, b, c] = gp;
const auto [d, e] = gp; auto [f, g] = 5; auto &[h, i] = mk(); struct B { int k : 3; int l; }; int f1() { d = 3; return a + d + z; } const auto &[m, n] = gp; void f2() { m = 1; n++; auto [o] = gp; }
auto [q] = P{1, 2}; auto [d, r] = gp;
