extern "C" int printf(const char *, ...);
namespace g { double ceil(double x) { return x + 1; } double fabs(double x) { return -x; } } double round(double x) { return 5; } static double trunc(double x) { return 6; } float ceilf(float x) { return 7; } double sqrt(double x) { return 8; } double exp(double x) { return 9; } double fma(double a, double b, double c) { return 10; }
int main() { double k = 2.5; printf("%g %g %g %g %g %g %g %g\n", g::ceil(k), g::fabs(k), round(k), trunc(k), ceilf(2.5f), sqrt(k), exp(k), fma(k, k, k)); }
