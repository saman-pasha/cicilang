extern "C" int printf(const char *, ...); struct M { int v; M(int k) : v(k) {} M(const M &o) : v(o.v) { printf("c "); } M(M &&o) : v(o.v) { o.v = 0; printf("m "); } }; struct P { M m; }; M g(M x) { return x; } struct H { M a; H(P &p, M P::*q) : a(static_cast<P &&>(p).*q) {} };
void t0() { P p{5}; M P::*q = &P::m; M a = static_cast<P &&>(p).*q; printf("%d %d\n", a.v, p.m.v);  }
void t1() { P p{5}; M P::*q = &P::m; M a(static_cast<P &&>(p).*q); printf("%d %d\n", a.v, p.m.v);  }
void t2() { P p{5}; M P::*q = &P::m; M a{static_cast<P &&>(p).*q}; printf("%d %d\n", a.v, p.m.v);  }
void t3() { P p{5}; M P::*q = &P::m; M a = P{3}.*q; printf("%d\n", a.v);  }
void t4() { P p{5}; M P::*q = &P::m; M a = g(static_cast<P &&>(p).*q); printf("%d %d\n", a.v, p.m.v);  }
void t5() { P p{5}; M P::*q = &P::m; H h(p, q); printf("%d %d\n", h.a.v, p.m.v); M *z = new M(static_cast<P &&>(p).*q); printf("%d\n", z->v); delete z;  }
void t6() { P p{5}; M P::*q = &P::m; const P cp{3}; M a = cp.*q; M b = static_cast<const P &&>(cp).*q; printf("%d %d\n", a.v, b.v); M c[2] = {static_cast<P &&>(p).*q, p.*q}; printf("%d %d\n", c[0].v, c[1].v);  }
int main() { t0(); t1(); t2(); t3(); t4(); t5(); t6(); return 0; }
