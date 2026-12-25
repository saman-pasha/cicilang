struct Fn { int operator()(int) const; }; struct S { Fn f; Fn g() const; Fn *p; };
Fn mk(); 
void t(S q, S *qp, Fn a[]) {
    q.f("x");
    q.g()("x");
    qp->f();
    mk()(1, 2);
    a[0]("x");
    (*q.p)("y");
    Fn{}("z");
    q.f(1); q.g()(2); mk()(3); a[1](4); (*q.p)(5); Fn{}(6);
    auto l = [](int *) { return 1; };
    l(2.5);
    [](int *) { return 1; }(2);
}
