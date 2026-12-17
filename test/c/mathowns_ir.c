/* a unit's own math functions: a static one is called, an external one is clang's builtin still (1.6.162) */
static double fabs(double x) { return x < 0 ? -x : x + 100; }
double floor(double x) { return x + 100; }
double ceil(double);
double g(double x) { return fabs(x) + floor(x) + ceil(x); }
