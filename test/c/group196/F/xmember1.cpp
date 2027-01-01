extern "C" int printf(const char *, ...); struct M { int v; M(int k) : v(k) {} M(const M &o) : v(o.v) { printf("c "); } M(M &&o) : v(o.v) { o.v = 0; printf("m "); } ~M() { printf("~ "); } }; struct P { M m; }; struct Q { M m; Q(int k) : m(k) {} }; struct B : M { using M::M; }; P mk() { return P{6}; } Q mq() { return Q(7); } int ty(M &) { return 1; } int ty(M &&) { return 2; } int ty(const M &) { return 3; } M by(M x) { return x; }
void t0() { M b = P{4}.m; printf("%d", b.v); printf("\n");  }
void t1() { M b = mk().m; printf("%d", b.v); printf("\n");  }
void t2() { M b = Q(4).m; printf("%d", b.v); printf("\n");  }
void t3() { M b = mq().m; printf("%d", b.v); printf("\n");  }
void t4() { printf("%d %d %d %d", ty(P{4}.m), ty(mk().m), ty(Q(4).m), ty(mq().m)); printf("\n");  }
void t5() { M b(P{4}.m); M c{mq().m}; printf("%d %d", b.v, c.v); printf("\n");  }
void t6() { printf("%d", by(P{4}.m).v);  printf("%d", by(mq().m).v); printf("\n");  }
void t7() { M *p = new M(P{4}.m); printf("%d", p->v); delete p; M a[2] = {P{1}.m, mq().m}; printf("%d%d", a[0].v, a[1].v); printf("\n");  }
int main() { t0(); t1(); t2(); t3(); t4(); t5(); t6(); t7(); return 0; }
