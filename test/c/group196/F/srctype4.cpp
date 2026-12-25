struct S { typedef long *pointer; using vt = long; using ft = float; pointer get(); vt *data(); pointer f; vt one(); vt n; ft fl(); struct In { int a; }; In in(); In ii; enum E { A }; E e(); };
int g1(int *);
int g2(S::vt *);
struct K { void m(S::pointer p); void k(S::vt); };
void t(S q, K k) {
    g1(q.get());
    g1(q.data());
    g1(q.f);
    g1(&q.n);
    g2(q.one());
    int *r = q.data(); r = q.get();
    r = q.f;
    S::vt *y = r;
    q.get() = 3;
    q.in() + 1;
    int i = q.in();
    i = q.ii;
    int *j = q.one();
    j = q.n;
    char c = q.get();
    k.m(r);
    k.k(r);
    q.n = r;
    q.f = r;
    q.n.x = 1;
    q.f->x = 1;
    *q.n;
    q.f();
    q.one()();
    -q.f;
    q.n % 2.0;
    q.fl() % 2;
    q.e() + r;
    (int)q.get();
    (int *)q.fl();
    static_cast<int *>(q.data());
    static_cast<int>(q.in());
    delete q.n;
    if (q.in()) {}
    switch (q.fl()) {}
    switch (q.f) {}
    throw;
}
S::pointer rr(int *p) { return p; }
int *rs(S q) { return q.get(); }
