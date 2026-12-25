struct A { A(int) {} };
struct B : A { using A::A; const int c; };
struct C : A { using A::A; int &r; };
struct X { X() = delete; X(int); }; struct Y { Y(int); };
struct D : A { using A::A; X x; };
struct E : A { using A::A; int k; Y y; };
struct F : A, Y { using A::A; };
struct G : A, X { using A::A; };
struct J : A { using A::A; const int c = 4; int &r; Y y{5}; };
struct Z { const int q; }; struct K : A { using A::A; Z z; };
void f() { B b(1); C c(2); D d(3); E e(4); F f(5); G g(6); new B(8); J j(9); K k(10); }
