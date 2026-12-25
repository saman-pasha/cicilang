// 1.6.214: a record's member given one item in braces, defined in its declaration or before it
extern "C" int printf(const char *, ...);
struct V2 { int k; }; struct In { V2 v; }; union Un { int i; double d; };
struct A { typedef double T; struct W2 { int T; } w{ 3 }; struct W3 { int k; } x = { 4 }, y{ 5 }; int q{ 2 }; };
struct B { V2 w{ 3 }; In i{ { 6 } }; In j{ 7 }; Un u{ 8 }; V2 c = V2{ 9 }; int a[2]{ 1 }; };
struct C { V2 w{ 3 }; C() { } C(int k) : w{ k } { } }; template <class T> struct D { struct E { T t; } e{ T(2) }; V2 w{ 1 }; };
int main() { A a; B b; C c, c1(5); D<int> d; D<double> f; printf("%d %d %d %d\n", a.w.T, a.x.k, a.y.k, a.q); printf("%d %d %d %d %d %d\n", b.w.k, b.i.v.k, b.j.v.k, b.u.i, b.c.k, b.a[0] + b.a[1]); printf("%d %d %d %g %d\n", c.w.k, c1.w.k, d.e.t, f.e.t, f.w.k); return 0; }
