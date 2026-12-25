// 1.6.214: an overload set's name ranks the pointers and references to functions that take it
extern "C" int printf(const char *, ...);
int sq(int x) { return x * x; } double sq(double x) { return x * x * 2; } int apply(int (&f)(int), int x) { return f(x); } double apply(double (*f)(double), double x) { return f(x); } int app2(int (*f)(int), int x) { return f(x); } double app2(double (*f)(double), double x) { return f(x); }
struct A { int go(int (*f)(int), int x) { return f(x); } double go(double (*f)(double), double x) { return f(x); } };
int more(); int main() { printf("%d\n", more()); printf("%d %g\n", apply(sq, 3), apply(sq, 1.5)); printf("%d %g\n", app2(sq, 3), app2(&sq, 1.5)); A a; printf("%d %g\n", a.go(sq, 3), a.go(sq, 1.5)); }
template <class T, class F> T tapp(T x, F f) { return f(x); } double (*dp)(double) = sq; struct K { static int s(int x) { return x + 1; } static char s(char c) { return c; } }; int use(int (*f)(int)) { return f(1); } int use(char (*f)(char), int) { return f('a'); }
int more() { return use(K::s) + use(&K::s, 1) + tapp(3, (int (*)(int))sq) + (int)dp(2.0); }
