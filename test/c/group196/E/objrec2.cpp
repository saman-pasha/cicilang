extern "C" int printf(const char *, ...);
static int dd; struct T { int v; T(int x = 0) : v(x) {} ~T() { ++dd; } };
struct E3 { struct { T x; int y; } q; };
struct E4 { struct { T x[2]; } q; struct { struct { T z; } w; } u; };
struct E5 { struct { T x; int y; } q[2]; };
struct { T x; } gg; static struct { T a, b; } gh;
typedef struct { T x; int y; } TD; struct E6 { TD q; };
int main() { { E3 c; } printf("e3 %d\n", dd); dd = 0; { E4 c; } printf("e4 %d\n", dd); dd = 0;  { E5 c; } printf("e5 %d\n", dd); dd = 0; { struct { T x; } l, m; } printf("l %d\n", dd); dd = 0; { E6 c; } printf("e6 %d\n", dd); dd = 0; return 0; }
