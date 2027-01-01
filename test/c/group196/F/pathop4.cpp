struct W { int c; W(int k) : c(k) {} }; struct P { int a, b; }; struct R { W w; R(int k) : w(k) {} ~R() {} };
struct Z : W, P, R { int m; Z(int k) : W(k), P{k, k}, R(k), m(k) {} Z &operator=(const Z &o) { W::operator=(o); P::operator=(o); R::operator=(o); m = o.m + 1; return *this; } };
int main() { Z z(1), y(5); z = y; W w(3), v(4); w.operator=(v); W *q = &w; q->operator=(W(9)); int r = z.W::c + z.a + z.R::w.c + z.m + w.c; P p{1, 2}, s{3, 4}; p.operator=(s); return r + p.b; }
