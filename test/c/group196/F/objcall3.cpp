struct Fn { int operator()(int) const; int operator()(int *, int = 0); }; struct None { None(); int a; };
struct B { void operator()(int); }; struct D : B { int k; };
struct Sur { using FP = int (*)(int); operator FP() const; }; struct Tm { template <class T> void operator()(T *) const; };
struct S { Fn f; None n; D d; Tm t; Sur s; void m() { f("x"); n(); this->n(1); d("y"); t(1); s(1); f(1); d(2); } };
Fn gf; None gn; D gd;
void t(const Fn cf, D d, Sur s, Tm t, Fn f) {
    gf("x"); gn(2); gd("z"); cf(0, 1); d(); s("a"); s(1); t(1); f(1, 2, 3); gf(1); gd(3); d(4);
    int k; t(&k);
    const D cd = d; cd(1);
    decltype(gf(1)) z = 1; (void)z;
    auto g = [](auto x) { return x; }; g(); g(1, 2);
    auto h = [&](int a, int b) { return a + b + k; }; h(1); h("a", 2);
}
