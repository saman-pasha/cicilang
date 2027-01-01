/* the program's operator templates by their Itanium names (1.6.196) */
namespace n1 { namespace n2 {
struct A { int v; };
template <class T> bool operator<(A a, T t) { return a.v < t; }
template <class T> A operator-(A a, T *t) { return A{a.v - *t}; }
template <class T> struct W { T t; };
template <class T> A operator-(W<T> a) { return A{(int)-a.t}; }
template <class T> W<T> &operator+=(W<T> &a, T b) { a.t += b; return a; }
template <class T> W<T> &operator++(W<T> &a) { ++a.t; return a; }
template <class T> W<T> operator++(W<T> &a, int) { W<T> b = a; ++a.t; return b; }
} }
template <class T> int operator+(n1::n2::A a, T *t) { return a.v + (t != 0); }
template <class T> int operator*(n1::n2::W<T> a) { return (int)a.t; }
template <class T> int operator*(n1::n2::W<T> a, T b) { return (int)(a.t * b); }
template <class T> int operator&(n1::n2::W<T> a, n1::n2::W<T> b) { return (int)(a.t + b.t); }
template <char... Cs> constexpr int operator""_cc() { return sizeof...(Cs); }
template <class T, class U> n1::n2::W<T> operator,(n1::n2::W<T> a, n1::n2::W<U> b) { return b.t != 0 ? a : a; }
extern "C" int printf(const char *, ...);
int plus_sym(n1::n2::A, int *) asm("_ZplIiEiN2n12n21AEPT_"); bool less_sym(n1::n2::A, int) asm("_ZN2n12n2ltIiEEbNS0_1AET_");
n1::n2::A neg_sym(n1::n2::W<int>) asm("_ZN2n12n2ngIiEENS0_1AENS0_1WIT_EE");
int main() {
  n1::n2::A a = {1}; int x = 3; n1::n2::W<int> w{4}, w2{5}; n1::n2::W<double> d{2.5};
  printf("%d %d %d %d %d %d %d %d\n", a < 3, a + &x, *w, w * 3, w & w2, 1234_cc, (a - &x).v, (-w).v);
  printf("%d %d %d\n", plus_sym(a, &x), less_sym(a, 0), neg_sym(w).v);
  w += 3; ++w; w++; (w, d); printf("%d\n", w.t);
}
