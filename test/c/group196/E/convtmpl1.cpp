extern "C" int printf(const char *, ...);
template <class T> struct A { T v{}; template <class U> operator A<U>() const { A<U> r; r.v = U(v) + 1; return r; } template <class U> explicit operator U *() const { return nullptr; } };
struct B { int k; template <class T> operator T() const { return T(k); } };
void take(A<double> a) { printf("%g\n", a.v); } A<long> ret(A<int> x) { return x; } int ti(int x) { return x; }
int main() { A<int> x; x.v = 4; A<double> y = x; A<double> z(x); take(x); printf("%g %g %ld\n", y.v, z.v, ret(x).v); y = x; B b{7}; int i = b; double d = b; printf("%d %g %d\n", i, d, ti(b)); }
