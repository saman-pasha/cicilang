struct H { int v = 1; H() = default; H(int a) : v(a) {} explicit H(const char *) : v(7) {} };
struct In { H h; }; struct In2 { int r = 5; H h; }; struct In3 : H { using H::H; H g; }; struct In4 : H { H g{3}; };
template<class T> struct W { T t; int k; W() : k(1) {} W(int) : t(4), k(2) {} };
int f() { In x; In2 y; In3 z; In4 w; W<H> u; W<H> v(1); H a[2]; H b = 2; H c{"x"}; H *p = new H; int r = p->v; delete p; return x.h.v + y.h.v + z.g.v + w.g.v + u.t.v + v.t.v + a[1].v + b.v + c.v + r; }
int main() { return f() - (1 + 1 + 1 + 3 + 1 + 4 + 1 + 2 + 7 + 1); }
