/* a comma of no effect in a global's value (1.6.196) */
#include <stdio.h>
double d[] = { (1.5, 2.5), 1 << 1 + 1 };
double e = (1.5, 2.5);
static float g[2] = { (1, 0.5f), (2.0, 3) };
const char *s = (1, "abc");
int *p = (2, &(int){5});
int k = 7; int *pk[] = { (1, &k) };
_Bool b = (0, 1);
int main(void) { static double z = (1, 4.5); printf("%g %g %g %g %g %s %d %d %d %g\n", d[0], d[1], e, g[0], g[1], s, *p, *pk[0], b, z); return 0; }
