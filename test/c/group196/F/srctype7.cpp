typedef long *Lp; typedef long L; typedef float Fl; struct In { int a; }; typedef In In2; enum E { A }; typedef E E2;
Lp gp(); L gl(); Fl gf(); In2 gi();
void t(L n, Lp f, Fl x, In2 i, long *r, int *p, long nn) {
    n = r;
    nn = r;
    n.x = 1;
    f->x = 1;
    *n;
    f();
    n();
    gl()();
    -f;
    n % 2.0;
    x % 2;
    (int)f;
    (int *)x;
    static_cast<int *>(f);
    static_cast<int>(i);
    delete n;
}
void t2(L n, Lp f, Fl x, In2 i, long *r, int *p, long nn) {
    switch (x) {}
    switch (f) {}
    ~x;
    ~f;
    f % 2;
    f + f;
    f + x;
    n[n];
    gi() + 1;
    -gp();
    *gf();
    n->a;
    i->a;
    gp().x;
    i.b;
    p = f; 
}
Lp rr(int *p) { return p; }
int *rs(Lp q) { return q; }
