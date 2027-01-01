// static functions and an unnamed namespace's of the math library's names, called: each the unit's own (1.6.173)
extern "C" { static double sqrt(double x) { return x + 1; } }
namespace { double floor(double x) { return x + 2; } }
static double ceil(double x) { return x + 3; }
extern "C" int printf(const char *, ...);
int main() { printf("%g %g %g\n", sqrt(4.0), floor(4.0), ceil(4.0)); return 0; }
