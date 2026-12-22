// FLAGS: -w
extern "C" int printf(const char *, ...);
typedef struct { int k; int dbl() { return 2 * k; } } Td, *TdP; Td td = {21}; TdP tp = &td; namespace n { typedef struct { int k = 3; int dbl() { return 3 * k; } } Td; Td t; } typedef struct { int a = 4; } Df; typedef struct Nm { int z; int g() { return z; } } Nm2, *NmP;
typedef struct { int p, q; } Plain; struct { int a; int get() { return a; } } g1 = {6}; auto g2 = g1; union U { int i; int g() { return i; } } u2;
int f(const Td &t) { return t.k; }
int main() { Df d; Nm2 q = {5}; NmP np = &q; Plain pl = {1, 2}; auto g3 = g1; g2.a++; u2.i = 9; printf("%d %d %d %d %d %d %d\n", td.dbl(), tp->dbl(), n::t.dbl(), d.a, f(td), q.g(), np->g()); printf("%d %d %d %d %d\n", n::t.k, pl.q, g2.get(), g3.get(), u2.g()); { typedef struct { int k; int dbl() { return 5 * k; } } Td; Td x = {2}; printf("%d\n", x.dbl()); } }
