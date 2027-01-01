/* globals whose initializers name const floating objects (1.6.91): clang folds the name to its initializer's value, rounded to
   its own type, as GNU's extension; each was `not lowered yet: global_init(id(...))' */
#include <stdio.h>
const double kd = 2.0;
const float kf = 2.5f;
const double third = 1.0 / 3;
static const double s = 2;
double y = kd;
int z = kd;
double yf = kf;
float f = third;
static double t = s * 2;
long w = third * 300;
double neg = -kd + 0.5;
const float tenth = 0.1f;
double wide = tenth;
const float kq = 0.1;
double wq = kq;
int main(void) {
  printf("%g %d %g %.9g %g %ld %g %.17g %.17g\n", y, z, yf, f, t, w, neg, wide, wq);
  return 0;
}
