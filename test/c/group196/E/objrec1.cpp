extern "C" int printf(const char *, ...);
static int dd; struct T { int v; T(int x = 0) : v(x) {} ~T() { ++dd; } };
struct A1 { T x; int y; }; struct E3 { A1 q; }; struct E4 { struct N1 { T x; int y; } q; }; 
struct { T x; } gg; static struct N2 { T a, b; } gh;
typedef struct N3 { T x; int y; } TD; struct E6 { TD q; };
int main() { { A1 c; } printf("a1 %d\n", dd); dd = 0; { E3 c; } printf("e3 %d\n", dd); dd = 0; { E4 c; } printf("e4 %d\n", dd); dd = 0;  { struct N4 { T x; } l, m; } printf("l %d\n", dd); dd = 0; { E6 c; } printf("e6 %d\n", dd); dd = 0; { TD c; } printf("td %d\n", dd); dd = 0; return 0; }
