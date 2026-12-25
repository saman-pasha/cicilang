#include <cstdio>
struct A { int a; A(int k) : a(k) {} };
struct B { int b = 5; B() {} };
struct B2 { int b2 = 6; };
struct M1 : B { int z; };
struct M2 : B, B2 { int z; };
struct M3 : B2, B { int z; };
struct M4 { B b; int z; };
struct M5 : B, A { int z = 3; };
struct M6 : A, B { int z = 3; };
struct M7 { A a; B b; int z = 8; };
int main() {
    M1 a{ {}, 4 }; M2 b{ {}, {}, 5 }; M3 c{ {}, {}, 6 }; M4 d{ {}, 7 }; M5 e{ {}, {3}, 4 }; M6 f{ {4}, {}, 9 }; M7 g{ {4}, {}, 9 };
    printf("%d %d | %d %d %d | %d %d %d | %d %d | %d %d %d | %d %d %d | %d %d %d\n", a.b, a.z, b.b, b.b2, b.z, c.b, c.b2, c.z, d.b.b, d.z, e.a, e.b, e.z, f.a, f.b, f.z, g.a.a, g.b.b, g.z);
    M5 h{ {}, 3 }; M6 i{ 4 }; M7 j{ 4 }; M1 k{}; M2 l{}; M3 m{ {} }; M5 *p = new M5{ {}, {7} };
    printf("%d %d %d | %d %d %d | %d %d %d | %d | %d %d | %d %d | %d %d %d\n", h.a, h.b, h.z, i.a, i.b, i.z, j.a.a, j.b.b, j.z, k.b, l.b, l.b2, m.b, m.b2, p->a, p->b, p->z); delete p;
}
