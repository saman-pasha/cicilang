struct I;
struct M { int a; I i; };
M m;
struct M2 { int a; I i; } m2;
struct K { union { int a; I i; }; };
struct K2 { union Z { I j; } z; int f() { return 0; } };
int main() { m.a = 1; m2.a = 2; M q; return m.a; }
struct K3 { struct Z { int a; I j; }; Z z; };
struct K4 { struct Y { struct X { I k; } x; }; Y y; int g(int p); };
