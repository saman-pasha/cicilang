#include <stdio.h>
double ratio(double num, double den) {
  double result = num / den;
  eturn result > 1.0 ? 1.0 : result;
}
