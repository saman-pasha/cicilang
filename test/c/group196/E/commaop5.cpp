extern "C" int printf(const char *, ...);
struct T { int v; T(int x = 0) : v(x) { printf("+%d ", v); } T(const T &o) : v(o.v + 100) { printf("c%d ", v); } ~T() { printf("-%d ", v); } }; T f(int x) { return T(x); } struct A { T t; int k; };
T g(int k) { return f(9), T(k); } int by(T t) { return t.v; }
int main() { T b = (T(2), T(3)); printf("| "); T c((T(4), f(5))); T d{(f(6), T(7))}; printf("| "); T e = g(8); A a = {(T(10), T(11)), 1}; T *p = new T((T(12), T(13))); delete p; printf("| %d ", by((T(14), T(15)))); const T &r = (T(16), T(17)); printf("%d\n", b.v + c.v + d.v + e.v + a.t.v + r.v); return 0; }
