struct S { typedef long *pointer; using vt = long; pointer get(); vt *data(); pointer f; vt one(); vt n; struct In { int a; }; In in(); In ii; };
int g1(int *);
int g2(S::vt *);
struct K { void m(S::pointer p); void k(S::vt); void o(S::vt, S::pointer = 0); void o(int *); };
void t(S q, K k, int *r) {
    g2(q.one());
    g2(3);
    g2(r);
    g1(q.one());
    k.m(r);
    k.k(r);
    k.o(q.get(), 3);
    q.in() + 1;
    q.ii + 1;
    -q.in();
    q.in() == q.ii;
    if (q.ii) {}
    q.in()();
    q.ii[1];
    q.in().b;
    q.ii.b = 1;
}
