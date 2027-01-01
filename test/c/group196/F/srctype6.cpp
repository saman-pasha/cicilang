struct S { typedef long *pointer; using vt = long; using ft = float; pointer get(); vt *data(); pointer f; vt one(); vt n; ft fl(); struct In { int a; }; In in(); In ii; enum E { A }; E e(); };
void t(S q, long *r, int *p) {
    q.n = r;
    q.f = p;
    q.n.x = 1;
    q.f->x = 1;
    *q.n;
    q.f();
    q.one()();
    -q.f;
    q.n % 2.0;
    q.fl() % 2;
    (int)q.get();
    (int *)q.fl();
    static_cast<int *>(q.data());
    static_cast<int>(q.in());
    delete q.n;
    switch (q.fl()) {}
    switch (q.f) {}
}
S::pointer rr(int *p) { return p; }
int *rs(S q) { return q.get(); }
S::vt ru(int *p) { return p; }
int rv(S q) { return q.in(); }
