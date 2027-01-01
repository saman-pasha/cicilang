#include <cstdio>
struct H { typedef struct M { int a; } M; M m; typedef struct K { int b; int g() { return b; } } *KP; K k; KP kp; typedef union U { int i; char c; } U; U u; typedef enum E { e1 = 3 } E; E e; };
int main() { H h; h.m.a = 3; h.k.b = 4; h.kp = &h.k; h.u.i = 5; h.e = H::e1; printf("%d %d %d %d\n", h.m.a, h.kp->g(), h.u.i, h.e); H::M m = { 6 }; H::K k = { 7 }; printf("%d %d %d\n", m.a, k.g(), (int) sizeof(H)); }
