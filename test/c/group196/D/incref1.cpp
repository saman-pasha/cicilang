class P; struct Q;
int val(P &); int cval(const Q &); P &get(); P *make();
int k(P *z) { P &r = *z; return val(r); }
int k2() { return val(get()); }
int k3(Q *q) { const Q &c = *q; return cval(c) + cval(*q); }
P *k4(P &r) { return &r; }
P *k5(P *p) { return &*p; }
struct H { P *p; Q &q; };
int k6(H *h) { return val(*h->p) + cval(h->q); }
P &k7(P *a, P *b, bool c) { return c ? *a : *b; }
int main() { return 0; }
