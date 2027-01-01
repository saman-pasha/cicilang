struct CE { int v; consteval CE(int x) : v(x) {} };
CE f9(int a) { return CE(a); }
int f(CE c) { return c.v; }
int f10(int a) { return f(a); }
int f11(int a) { CE *p = new CE(a); int r = p->v; delete p; return r; }
CE f12(int a) { return a; }
int f13(int a) { CE c{a}; CE d = a; return c.v + d.v; }
struct H { CE c; H(int k) : c(k) {} H() : c(4) {} };
int f14() { return CE(5).v + f(6) + H().c.v; }
