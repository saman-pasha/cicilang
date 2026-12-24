struct Bs { int v; Bs(int v) : v(v) {} Bs(int a, int b) : v(a + b) {} };
template <class T> struct Mixin : T { using T::T; using Base = T; int g() { return T::v; } };
template <class T> struct Mx2 : T { using Base = T; using Base::Base; int g() { return T::v; } }; struct Plain : Bs { using Bs::Bs; }; template <class X> struct Tb { X x; Tb(X x) : x(x) {} }; template <class X> struct Dt : Tb<X> { using Tb<X>::Tb; X k() { return this->x; } }; template <class X> struct Dt2 : Tb<X> { using B2 = Tb<X>; using B2::B2; X k() { return this->x; } };
int main() { return Mixin<Bs>(3).g() + Mx2<Bs>(4, 5).g() + Plain(1).v + Dt<int>(6).k() + Dt2<int>(7).k(); }
