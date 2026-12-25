#include <cstdio>
struct A { int a; A(int k) : a(k) {} };
struct B { int b = 5; B() {} };
struct L { const char *n; L(const char *s) : n(s) { printf("+%s ", n); } ~L() { printf("-%s ", n); } };
struct M8 : A { int z = 3; };
struct M9 : A { B b; int z = 3; };
struct Ma : B, L { int z = 3; };
struct Mb { M8 m; int k = 4; };
struct Mc : M8, B { };
template <class... Ts> struct Ov : Ts... { };
M8 gl{ {2} };
Ma gm{ {}, {"g"} };
M8 f(int k) { return { {k} }; }
int use(const M8 &m) { return m.a * 10 + m.z; }
int main() {
    M8 a{ {4} }; M8 b{ 5, 6 }; M9 c{ {7} }; M9 d{ 8, {}, 9 }; Mb e{ { {1} } }; Mc g{ { {2} } }; Ov<A, B> o{ {3}, {} };
    printf("%d %d | %d %d | %d %d %d | %d %d %d | %d %d %d | %d %d %d | %d %d\n", a.a, a.z, b.a, b.z, c.a, c.b.b, c.z, d.a, d.b.b, d.z, e.m.a, e.m.z, e.k, g.a, g.z, g.b, o.a, o.b);
    printf("%d %d | %d %d | %d %d\n", gl.a, gl.z, gm.b, gm.z, f(3).a, use({ {7} }));
    { Ma m{ {}, {"x"} }; printf("%d %s %d\n", m.b, m.n, m.z); }
    M8 arr[2] = { { {1} }, { {2}, 8 } }; printf("\n%d %d %d %d\n", arr[0].a, arr[0].z, arr[1].a, arr[1].z);
    M8 *p = new M8{ {6} }; Ma *q = new Ma{ {}, {"n"}, 1 }; printf("%d %d %d %s %d\n", p->a, p->z, q->b, q->n, q->z); delete p; delete q;
    static M8 st{ {9} }; const M9 cm = { {1}, {}, 2 }; printf("%d %d %d %d %d\n", st.a, st.z, cm.a, cm.b.b, cm.z);
}
