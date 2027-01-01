struct R { int a; int z[2]; };
struct T1 { R r; int b; T1() : b(r.a) {} };
struct T2 { R r[2]; int b; int c; T2() : b(r[1].a), c(b) {} };
struct T3 { int b; R r; T3() : b(r.a) {} };
struct T4 { int q; R r; int b; T4() : b(r.a + q) {} };
struct T5 { int b; R r; T5() : b(r.z[1]), r() {} };
struct T6 { int b; R r[2]; int &k; T6(int &g) : b(r[1].a), k(g) {} T6(int &g, int) : b(k), k(g) { b = r[0].a; } };
union Un { int a; float f; };
struct T7 { int b; Un u; T7() : b(u.a) {} T7(int) : b(sizeof(u.a)) { b = u.a; } };
struct T8 { R r; int b; T8() : r(), b(r.a) {} T8(int) : r{b, {1, 2}} {} };
int main() { int g = 1; T1 a; T2 b; T3 c; T4 d; T5 e; T6 f(g); T7 h; T8 i; return 0; }
