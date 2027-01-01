#include <float.h>
#include <stdio.h>
#include <limits.h>
_Static_assert(FLT_EPSILON < 1e-5 && DBL_DIG >= 15, "fp");
_Static_assert(DBL_MAX > 1e300, "max"); _Static_assert(1.0f == 1.0, "eq"); _Static_assert(!0.0, "not");
_Static_assert(LDBL_MANT_DIG > 50 && LDBL_MAX > 1, "ld"); _Static_assert("s", "str");
enum { X = 1.5 > 1, Y = 2.0 < 1 ? 3 : 4, Z = 0.5 && 1, W = -1.0 <= INT_MIN };
static const int t = 3.5 >= 3.5, u[] = { 1.0 / 3 < 0.34, 1e10 > UINT_MAX };
struct B { unsigned b : (2.5 > 2) + 1; };
int main(void) { struct B b = { 3 }; switch (X) { case 1.5 > 1: puts("one"); break; case 2 * (2.0 > 1): puts("two"); } printf("%d %d %d %d %d %d %d %d\n", X, Y, Z, W, t, u[0], u[1], b.b); return 0; }
