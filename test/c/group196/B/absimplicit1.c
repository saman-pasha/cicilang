#include <math.h>
int approx(double a, double b) { return abs(a - b) < 1e-6; }
int appr2(double a, unsigned u, long l) { return abs(a) + abs(u) + abs(l) + labs(a) + abs(&u); }
