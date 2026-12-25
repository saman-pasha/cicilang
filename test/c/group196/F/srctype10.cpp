extern "C" int printf(const char *, ...);
struct R { int q; };
struct S {
    typedef long *pointer; using vt = long; struct In { int a; };
    vt *data() const; pointer get() const; In in() const; vt n; In ii;
    void one(int *); void one2(const In &); void two(pointer); void two(pointer, int); void three(vt *, In);
    void f(R o, int *r, In i) {
        pointer a = o; vt b = o; vt *c = o;
        two(r); this->two(r); three(o, i); three(&n, o);
        one(data()); one(i); one2(o);
    }
};
void t(S s, int *p, R o) {
    bool b = p == s.data(); printf("%d\n", s.data()); printf("%d %s\n", s.n, s.get());
    s.one(s.data()); s.one(s.get()); s.one(s.ii); s.one(s.n); s.two(p); s.three(p, s.ii);
    s.two(s.in());
}
