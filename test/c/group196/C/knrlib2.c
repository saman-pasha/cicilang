int printf(const char *, ...);
float fabsf(x) float x; { return x < 0 ? -x : x; }
int toupper(c) int c; { return c + 1; }
float twice(x) float x; { return x * 2; }
double sqrt(x) double x; { return x + 1; }
int main(void) { printf("%g %d %g %g\n", fabsf(-2.5f), toupper(65), twice(1.5f), sqrt(4)); float f = -3; printf("%g\n", fabsf(f)); return 0; }
