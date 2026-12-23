// references of static storage bound at compile time
#include <cstdio>
struct B { int b; }; struct D : B { int d; };
struct S { int v; int a[3]; S *n; };
int o = 1; int arr[3] = {1, 2, 3}; S s{5, {1, 2, 3}, nullptr}; D dd; const int kc = 4; const double kd = 2.5;
int &r1 = o; int &r2 = arr[1]; int &r3 = s.v; int &r4 = s.a[2]; int &r5 = r1; int &r6 = r2;
const int &c1 = 5; const int &c2 = kc; const double &c3 = 3; const double &c4 = kc; const int &c5 = kc + 1;
B &b1 = dd; S sq{7,{4,5,6},nullptr}; const S &s1 = sq; int &&rr = 8; const char *const &cp = "abc"; int (&ra)[3] = arr; int (&f)(const char *, ...) = printf;
int main() { r1 = 9; r2 = 8; r3 = 7; r4 = 6; printf("%d %d %d %d %d %d\n", o, arr[1], s.v, s.a[2], r5, r6); printf("%d %d %g %g %d\n", c1, c2, c3, c4, c5); b1.b = 3; printf("%d %d %d %s %d\n", dd.b, s1.a[1], rr, cp, ra[1]); f("ok\n"); }
