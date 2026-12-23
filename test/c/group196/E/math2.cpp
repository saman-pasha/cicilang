extern "C" int printf(const char *, ...);
struct V { double k; double ceil() { return k; } double floor(double x) const { return x * 2; } static double fabs(double x) { return x * 3; } };
template<class T> T round(T x) { return x * 4; } namespace z { inline double sqrt(double x) { return x * 5; } using std_t = double; } using z::sqrt;
struct A { double v; }; A floor(A a) { return A{a.v - 1}; } double fmax(A a, A b) { return a.v + b.v; }
int main() { V v{1.5}; printf("%g %g %g %g %g %g %g\n", v.ceil(), v.floor(1.5), V::fabs(-1.0), round(1.5), z::sqrt(4.0), floor(A{1.5}).v, fmax(A{1}, A{2})); double (*p)(double) = z::sqrt; printf("%g\n", p(1.0)); }
