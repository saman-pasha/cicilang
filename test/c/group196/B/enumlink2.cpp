// ... in C++, a case of another enumeration than its switch's, and two of no tag in a function's body (1.6.214)
enum { A1 = 1 } a; enum { B1 = 1 } b; typedef enum { C1 } C; C c; enum D { D1 } d;
int f(void) { return (a == b) + (a == c) + (c == d) + (a == d) + (A1 == B1) + (c == C1) + (c == D1); }
int g(void) { enum { P } p = P; enum { Q1 } q = Q1; return p == q; }
int h(void) { switch (c) { case D1: return 1; } switch (a) { case B1: return 1; } return a ? 1 : 0; }
int k(int z) { return (z ? a : b) + (z ? c : d) + (a + b) + (c - d); }
enum class S1 { X }; enum U { UX, UY, UZ };
int sw(U u, C c, D d) { switch (u) { case UX: case C1 + 1: return 2; default: { switch (d) { case D1: return 4; } } case (U)2: return 3; } switch (c) { default: case A1: return 1; } }
struct Q { int m() {
    enum { X, Y } e = X;
    enum { Z } z = Z;
    return e == z; } };
void f3() { struct L { enum { A } a; int m() { enum { B } b = B; return a == b; } }; }
int g2() { enum { P } p = P; enum { Q1 } q = Q1; return p == q; }
