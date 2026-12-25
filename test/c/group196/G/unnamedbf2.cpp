// ... in a nested record, an anonymous struct and union, and an array (1.6.196)
enum E { A, B }; struct S { enum T { U, V }; char a; int : 8; T t; double d; int e; }; struct C { C(int x) : k(x) {} int k; }; struct G { int a; int : 4; int : 0; C c; short s; };
struct H { int a; struct { int : 3; int b; }; union { int : 2; int u; double v; }; int z; };
int main() { S s = { 'a', S::V, 2.5, 3 }; G g = { 1, 7, 9 }; H h = { 1, 2, { 3 }, 4 }; G a[2] = { { 1, 2, 3 }, { 4, 5, 6 } }; __builtin_printf("%c %d %g %d | %d %d %d | %d %d %d %d | %d %d\n", s.a, s.t, s.d, s.e, g.a, g.c.k, g.s, h.a, h.b, h.u, h.z, a[1].c.k, a[1].s); return 0; }
