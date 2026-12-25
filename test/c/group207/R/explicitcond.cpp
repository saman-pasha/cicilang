// explicit(E) IS ASKED UNDER THE DEDUCED PARAMETERS ([dcl.fct.spec]/4): the conversion constructor template's condition over its own parameter
// held while that was unbound, and `W<long> w = 5;' had no constructor.
extern "C" int printf(const char *, ...);
template <class A, class B> struct cv { static const bool v = false; };
template <> struct cv<int, long> { static const bool v = true; };
template <class T> struct W { T v; template <class U> explicit(!cv<U, T>::v) W(U u) : v((T)u) {} };
template <class T> struct X { T v; template <class U> explicit(sizeof(U) > 4) X(U u) : v((T)u) {} X(long long) : v(100) {} };
struct Y { int k; explicit(false) Y(int x) : k(x) {} explicit(true) Y(double) : k(-1) {} };
int f(W<long> w) { return (int)w.v; }
W<long> mk() { return 4; }
int main() {
  W<long> w = 5; W<long> u = {6}; W<int> e('a'); X<int> a = 3; X<int> b(3L); X<int> c = 3L; Y y = 2.5; Y z(2.5);
  printf("%d %d %d %d %d %d %d %d %d %d\n", (int)w.v, (int)u.v, e.v, a.v, b.v, c.v, y.k, z.k, f(7), (int)mk().v);
  return 0;
}
