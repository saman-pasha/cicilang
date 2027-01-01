extern "C" int printf(const char *, ...);
template <class T> struct A { T v{}; template <class U> operator A<U>() const { A<U> r; r.v = U(v) + 1; return r; } };
int main() { A<int> x; x.v = 4; A<double> y = x; printf("%g\n", y.v); A<double> z(x); printf("%g\n", z.v); z = x; }
