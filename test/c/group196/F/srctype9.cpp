struct R { int q; };
struct Z {
    typedef int *Q; using V = long; struct In { int a; }; enum E { A };
    Q q; V v; In in; E e;
    void f(long *r, R o, Q p, const V cv) {
        Q a = r; V b = r; In c = o; E d = 1; Q *aa = r;
        q = r; v = r; in = o; e = 2;
        p = r; int k = p; cv.x = 1; *b; a.z = 1;
        const Q ca = r; Q *const pp = a;
        g(r); g(b); h(o); h(a);
    }
    void g(Q); static void h(V *);
    Q ret(long *r) { return r; }
    V ret2(R r) { return r; }
};
template <class T> struct W {
    typedef T *Q; typename T::V v; Q q;
    void f(long *r) { Q a = r; q = r; }
};
void t(W<Z> w, long *r) { w.f(r); w.q = r; w.v = r; }
