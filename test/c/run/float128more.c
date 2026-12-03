/* float128more.c -- GNU's __float128 beside a long double in the usual arithmetic conversions, the Q literal's own type, Q literals
   in a global's, an array's and a local's initializer, and the parts of a complex __float128 global (1.6.101: the forms that
   1.6.96's copies AR18, AR20, AR26 and AR27 left apart) */
#include <stdio.h>
__float128 g = 1.5Q;
__float128 h[2] = { 2.25Q, -0.5Q };
_Complex __float128 z = 1.5Q;
_Complex __float128 w = __builtin_complex(2.25Q, -0.5Q);
_Complex __float128 u = -3.0Q;
int main(void) {
  __float128 q = 1; long double l = 2;
  __float128 x = 3.75Q;
  printf("%d %d %d\n", _Generic(q + l, __float128: 1, long double: 2, default: 3), _Generic(l * q, __float128: 1, long double: 2, default: 3),
         _Generic(1.5Q, __float128: 1, long double: 2, default: 3));
  printf("%g %g %g %g\n", (double)g, (double)h[0], (double)h[1], (double)(x * 2.0Q));
  printf("%g %g %g %g %g %g\n", (double)__real__ z, (double)__imag__ z, (double)__real__ w, (double)__imag__ w, (double)__real__ u,
         (double)__imag__ u);
  return 0;
}
