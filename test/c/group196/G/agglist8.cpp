// an aggregate's object by a template's parameter, from braces, from parentheses, by new and by an assignment (1.6.196)
struct S { int a, b; }; struct C { int a, b; int f() const { return b; } }; struct P { S s; int k; }; union U { S s; int i; }; struct A { int v[2]; };
template <class X> int p1(int k) { X x = X({ k, 2 }); return x.b; }
template <class X> int p2(int k) { X x = X{ { k, 2 } }; return x.s.b; }
template <class X> int p3(int k) { X *x = new X({ k, 3 }); int r = x->b; delete x; return r; }
template <class X> int p4(int k) { X x({ k, 4 }); return x.b; }
template <class X> int p5(int k) { X x = X{ { k, 5 } }; return x.v[1]; }
template <class X> int p6(int k) { X x; x = { k, 6 }; return x.b; }
template <class X> int p7(int k) { X x = X{ k }; return x.a; }
template <class X, class Y> int p8(int k) { X x({ { k, 8 } }); Y y({ { k, 7 }, 1 }); return x.s.b * 10 + y.s.b; }
int main() { __builtin_printf("%d %d %d\n", p7<S>(1), p7<C>(2), (p8<U, P>(1))); __builtin_printf("%d %d %d %d %d %d %d %d %d %d %d\n", p1<S>(1), p1<C>(1), p2<P>(1), p2<U>(1), p3<S>(1), p3<C>(1), p4<S>(1), p4<C>(1), p5<A>(1), p6<S>(1), p6<C>(1)); }
