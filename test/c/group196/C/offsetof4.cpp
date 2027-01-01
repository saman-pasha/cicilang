/* cicilang 1.6.214: ... through a macro, with its note */
#define OFF(t, m) __builtin_offsetof(t, m)
struct S { int a; int b : 2; }; int f() { return OFF(S, zz); }
int g = OFF(S, b);
