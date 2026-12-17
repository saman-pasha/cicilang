// the C library's math functions declared extern "C" in C++: their calls are clang++'s, LLVM's intrinsics where its are (1.6.162)
extern "C" {
double sqrt(double); double pow(double, double); double exp(double); double exp2(double); double log(double); double log2(double);
double log10(double); double sin(double); double cos(double); double tan(double); double fabs(double); double floor(double);
double ceil(double); double trunc(double); double round(double); double rint(double); double nearbyint(double); double fmin(double, double);
double fmax(double, double); double fma(double, double, double); double copysign(double, double); float sqrtf(float); float powf(float, float);
double atan2(double, double); double ldexp(double, int); double fmod(double, double); long lround(double); double cbrt(double);
double expm1(double); double log1p(double); double asin(double); double sinh(double); double hypot(double, double); long double sqrtl(long double);
void sincos(double, double *, double *); void sincosf(float, float *, float *);
}
double f(double x, double y, float z) {
  return sqrt(x) + pow(x, y) + exp(x) + exp2(x) + log(x) + log2(x) + log10(x) + sin(x) + cos(x) + tan(x)
       + fabs(x) + floor(x) + ceil(x) + trunc(x) + round(x) + rint(x) + nearbyint(x) + fmin(x, y) + fmax(x, y)
       + fma(x, y, x) + copysign(x, y) + sqrtf(z) + powf(z, z) + atan2(x, y) + ldexp(x, 3) + fmod(x, y) + lround(x) + cbrt(x)
       + expm1(x) + log1p(x) + asin(x) + sinh(x) + hypot(x, y) + (double)sqrtl(x);
}
// a noexcept function's calls of them are calls, as clang++'s: no intrinsic is invoked
double h(double x, float z) noexcept { return floor(x) + sqrt(x) + fmin(x, 1.0) + sqrtf(z) + fmod(x, 2.0); }
// GNU's sincos, llvm.sincos on Darwin as clang++'s (1.6.165)
double sc(double x, float z) { double s, c; float a, b; sincos(x, &s, &c); sincosf(z, &a, &b); return s + c + a + b; }
