struct I;
struct M { int a; I i; };
M m;
struct M2 { int a; I i; } m2;
struct K { union { int a; I i; }; };
struct K2 { union Z { I j; } z; int f() { return z.j; } };
int main() { m.a = 1; m2.a = 2; M q; return m.a; }
