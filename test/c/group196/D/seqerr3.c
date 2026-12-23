// each enumerator and assertion that names nothing, and those that do not fold (1.6.196)
enum E { A = zz, B, C = 1 / 0, D = B + 1 };
enum F { G = A + 1, H = 1 / 0, I = yy, J = sizeof(ww), K = G };
int a[A + D + 1];
_Static_assert(xx, "q");
_Static_assert(A == 0, "r");
_Static_assert(sizeof(xx) == 0, "q");
int main(void) { enum { P = pp, Q = P }; _Static_assert(Q == 0 && rr, ""); return Q; }
