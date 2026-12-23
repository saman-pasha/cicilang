// the program's own functions of those names are no builtins (1.6.196)
int abs(int);
long labs(long x) { return x; }
static double fabs(double d) { return d; }
namespace m { float fabsf(float f) { return f; } }
struct Z { int abs(int x) { return x; } int k(double d) { return abs(d); } };
int main() { Z z; return abs(2L) + labs(2.5) + fabs(3) + m::fabsf(2.0) + z.abs(3L) + z.k(1.5); }
