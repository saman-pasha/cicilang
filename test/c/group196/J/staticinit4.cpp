// what the rule of a static data member's initializer keeps (1.6.214)
#include <cstdio>
struct Q { int a; Q(int k) : a(k) { } };
Q z = 5;
struct P { int a; int b; };
struct W { P p; int c; };
W w = { { 1, 2 }, 3 };
P mk() { return { 4, 5 }; }
P m = mk();
struct H { static P p; static Q q; static int *n; static const char *s; static double d; static int arr[]; static bool b; static unsigned char u; static P ps[2]; static int &r; static void (*f)(); static int H::*mp; int k; };
P H::p = { 6, 7 };
Q H::q = 8;
int *H::n = 0;
const char *H::s = "text";
double H::d = 3;
int H::arr[] = { 1, 2, 3 };
bool H::b = H::s;
unsigned char H::u = 'a';
P H::ps[2] = { { 1, 2 }, { 3, 4 } };
int g = 9;
int &H::r = g;
void fn() { puts("fn"); }
void (*H::f)() = fn;
int H::*H::mp = &H::k;
struct C { enum E { A, B }; static E e; static const int c = 5; static constexpr double d = 1; static inline const char *s = "in"; static inline P p = { 1, 2 }; static inline int *n = nullptr; static inline E f = B; };
C::E C::e = B;
template <class T> struct T1 { static T v; static T *p; static const char *s; };
template <class T> T T1<T>::v = 3;
template <class T> T *T1<T>::p = 0;
template <class T> const char *T1<T>::s = "tmpl";
template <> int T1<int>::v = 4;
int main() {
  H h; h.k = 12;
  H::f();
  printf("%d %d %d %d %d %s %g %d %d %d %d %d %d\n", z.a, w.c, m.b, H::p.b, H::q.a, H::s, H::d, H::arr[2], H::b, H::u, H::ps[1].a, H::r, h.*H::mp);
  printf("%d %d %g %s %d %d %d %g %d %s\n", C::e, C::c, C::d, C::s, C::p.b, C::n == nullptr, C::f, T1<double>::v, T1<int>::v, T1<int>::s);
  return T1<int>::p != nullptr;
}
