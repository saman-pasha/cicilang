// std::'s math functions of a float and of a double through <cmath>: each the intrinsic or the library's call that
// clang++'s is, the noexcept overloads' too, whose calls are no invoke (1.6.162)
#include <cmath>
#include <cstdio>
int main(int c, char **) {
  double x = c + 1.0;
  float z = (float) x;
  std::printf("%.6f %.6f\n", std::sqrt(x), (double) std::sqrt(z));
  std::printf("%.6f %.6f\n", std::floor(x + 0.5), (double) std::floor(z + 0.5f));
  std::printf("%.6f %.6f %.6f\n", std::fmin(x, 0.5), std::fabs(-x), std::ceil(x + 0.25));
  std::printf("%.6f %.6f %.6f\n", (double) std::trunc(z + 0.75f), std::round(x + 0.5), std::fma(x, x, 1.0));
  std::printf("%.6f %.6f %.6f\n", std::copysign(x, -1.0), (double) std::fmax(z, 3.0f), (double) std::ceil(z));
  return 0;
}
