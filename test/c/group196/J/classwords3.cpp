// a destructor marked override or final, a bit-field of no name with a qualifier, a base that is no name (1.6.214)
namespace a0 {
struct A { virtual void f(int); };
struct C : A { void f(int k); ~C() override; };
}
namespace a1 {
struct A { };
struct C : A { ~C() final; }; struct D : A { virtual ~D() override; }; struct E { ~E() override; };
}
namespace a2 {
struct A { virtual ~A(); };
struct C : A { ~C() final; }; struct D : A { ~D() override; }; struct E : D { virtual ~E() override; };
}
namespace a3 {
template <class T> struct A { virtual ~A(); }; template <class T> struct B { };
struct C : A<int> { ~C() override; }; struct D : B<int> { ~D() override; }; template <class T> struct E : B<T> { ~E() override; }; E<int> e;
}
namespace a4 {
struct A { const int c : 3; const int : 4;
 volatile unsigned : 2, x : 2; int : 3; struct { int a; }; const struct { int b; }; };
}
namespace a5 {
template <class T> struct A { T : 3; const T : 4; };
struct B { virtual void f(); const int : 0; };
}
