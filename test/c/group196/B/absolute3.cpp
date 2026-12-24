// std::abs is there where its header is (1.6.196)
#include <cstdlib>
#include <cmath>
int f(double d) {
  int a = labs(d);
  a += fabsf(d);
  return a;
}
