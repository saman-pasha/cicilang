struct A { int a; }; struct B { int b; }; struct D : A, B { int d; }; struct V : virtual B { int v; };
D &f1(const B &b) { return static_cast<D &>(b); }
V &f2(B &b) { return static_cast<V &>(b); }
V &&f3(B &b) { return static_cast<V &&>(b); }
const D &f4(const volatile B &b) { return static_cast<const D &>(b); }
