#include <complex.h>
double complex g1 = 1 + 2 * I, g2 = 3.0 * I - 1, g4 = -(1 + 2 * I), g5 = I * I, g6 = 1.5, g7 = ~(1 + 2 * I), g8 = (1 + 2 * I) * (3 - I);
float complex h1 = 1 + 2 * I; long double complex l1 = 1 - 2.5L * I;
struct S { double complex z[2]; int k; } s = { { 1 + I, 2 * I }, 4 };
int main(void) { extern int printf(const char *, ...); static double complex w = 4 * I;
#define P(z) printf("%g %g\n", (double)creal(z), (double)cimag(z))
P(g1); P(g2); P(g4); P(g5); P(g6); P(g7); P(g8); P(h1); P(l1); P(s.z[0]); P(s.z[1]); P(w); return s.k; }
