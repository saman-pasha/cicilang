#include <utility>
extern "C" int printf(const char *, ...); struct M { int v; M(int k) : v(k) {} M(const M &o) : v(o.v) { printf("c "); } M(M &&o) : v(o.v) { o.v = 0; printf("m "); } M &operator=(const M &o) { v = o.v; printf("C "); return *this; } M &operator=(M &&o) { v = o.v; o.v = 0; printf("V "); return *this; } }; struct P { M m; }; int by(M x) { return x.v; } int ov(M &&) { return 1; } int ov(const M &) { return 2; } struct K { M a; K(const M &x) : a(std::move(x)) {} };
void t0() { const M x{3}; const P p{4}; M b = std::move(x); printf("%d %d", b.v, x.v); printf("\n");  }
void t1() { const M x{3}; const P p{4}; M b(std::move(x)); M c{std::move(x)}; printf("%d %d", b.v, x.v); printf("\n");  }
void t2() { const M x{3}; const P p{4}; printf("%d %d", by(std::move(x)), x.v); printf("\n");  }
void t3() { const M x{3}; const P p{4}; printf("%d %d", ov(std::move(x)), ov(static_cast<const M &&>(x))); printf("\n");  }
void t4() { const M x{3}; const P p{4}; M b = std::move(p).m; M c = std::move(p.m); printf("%d %d", b.v, p.m.v); printf("\n");  }
void t5() { const M x{3}; const P p{4}; K k(x); printf("%d %d", k.a.v, x.v); M *q = new M(std::move(x)); printf("%d %d", q->v, x.v); delete q; printf("\n");  }
void t6() { const M x{3}; const P p{4}; M b(1); b = std::move(x); b = static_cast<const M &&>(x); b = std::move(p).m; printf("%d %d", b.v, x.v); printf("\n");  }
void t7() { const M x{3}; const P p{4}; M b = static_cast<const M &&>(x); printf("%d %d", b.v, x.v); printf("%d %d", by(static_cast<const M &&>(x)), x.v); M a[2] = {std::move(x), static_cast<const M &&>(x)}; printf("%d %d", a[1].v, x.v); printf("\n");  }
int main() { t0(); t1(); t2(); t3(); t4(); t5(); t6(); t7(); return 0; }
