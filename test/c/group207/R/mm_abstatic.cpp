struct A { virtual void f() = 0; }; template <class T> struct B { virtual T f() = 0; }; template <class T> struct F;
struct S { static A a; static B<int> b; static F<int> c; };
