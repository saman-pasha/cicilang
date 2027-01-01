/* enumerations that have no name for linkage are compared and converted with no word, a typedef's of no tag by its name (1.6.214) */
enum { A1 = 1 } a; enum { B1 = 1 } b; typedef enum { C1 } C; C c; enum D { D1 } d;
int f(void) { return (a == b) + (a == c) + (c == d) + (a == d) + (A1 == B1) + (c == C1) + (c == D1); }
int g(void) { enum { P } p = P; enum { Q1 } q = Q1; return p == q; }
int h(void) { switch (c) { case D1: return 1; } switch (a) { case B1: return 1; } a = b; c = d; return a ? 1 : 0; }
int k(int z) { return (z ? a : b) + (z ? c : d) + (a + b) + (c - d); }
void m(void) { c = D1; d = C1; C c2 = d; enum D d2 = c; typedef C CC; CC c3 = c; extern void t(C); t(d); a = d; d = a; c = A1; }
