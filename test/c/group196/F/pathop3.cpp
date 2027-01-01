struct B { int v; template <class T> T f(T k) { return k + v; } template <class T> static T g() { return 3; } template <int I> int h() { return I * v; } };
struct D : B { template <class T> T f(T) { return 0; } };
template <class T> int t(T &d) { return d.B::template f<int>(1) + d.template h<4>() + d.B::template h<2>(); }
int main() { D d; d.v = 5; D *p = &d; int r = d.B::f<int>(2); r += p->B::f<long>(3); r += d.B::f(4); r += d.B::g<int>(); r += p->B::h<6>(); r += d.B::template h<2>(); return r + t(d) - 100; }
