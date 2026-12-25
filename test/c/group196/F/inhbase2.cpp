#include <cstdio>
struct A { int a; A(int k) : a(k) {} };
struct B { int b = 5; B() {} };
struct M0 : B, A { int z; };
struct Vb : virtual A { using A::A; int w = 2; Vb() : A(9) {} };
struct Vc : virtual B { using B::B; int w = 2; };
template <class T> struct W { T t; W(T a) : t(a) {} };
struct Two : W<int>, W<char> { using W<int>::W; using W<char>::W; Two() : W<int>(1), W<char>('a') {} };
struct Three : W<int>, B { using base = W<int>; using base::base; };
struct Four : W<int>, B { using base = W<int>; using base::W; };
struct Amb : A, B { using A::A; Amb(const Amb &o) : A(o.a + 1) {} };
int main() {
    M0 m{ {}, {3}, 4 }; Vb v(3); Vb v2; Vc c;
    printf("%d %d %d | %d %d | %d %d\n", m.b, m.a, m.z, v2.a, v2.w, c.b, c.w);
    Two t; Three r(6); Four f(8); Amb a(1); Amb a2 = a;
    printf("%d %c %d %d %d %d %d %d\n", t.W<int>::t, t.W<char>::t, r.t, r.b, f.t, f.b, a.a, a2.a);
}
