enum class A; enum class A; enum U : short; namespace n { enum class D; struct K { D d; U u; }; }
struct S { A a; U b; int f(A); static A z; };
int S::f(A x) { return x; }
int g() { S s; s.a = 3; int k = s.b; U q = s.a; return k; }
A h() { return A::x; }
template <class T> T w(T t) { return t; }
int v(U u) { return w(u) + w(A{2}); }
