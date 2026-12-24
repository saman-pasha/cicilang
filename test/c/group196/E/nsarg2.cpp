extern "C" int printf(const char *, ...);
enum class E { a }; typedef int F; namespace n { long E[2] = {7, 8}; int F(int x) { return x + 1; } }
template <long *P> struct W { long g() { return P[1]; } }; template <int (*G)(int)> struct Z { int c() { return G(4); } };
template <class T> struct V { T v; }; template <long *P> long w() { return P[0]; }
int main() { W<n::E> a; Z<n::F> z; V<E> e{E::a}; V<F> f{3}; printf("%ld %d %d %d %ld\n", a.g(), z.c(), (int) e.v, f.v, w<n::E>()); }
