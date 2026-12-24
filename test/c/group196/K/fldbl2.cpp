long double f(long double x) { return x; } template <class T> T g(T x) { return x; } int h(long double *, _Complex long double); int h(long double *, _Complex long double) { return 1; }
template long double g(long double);
