// built by cicilang++ beside params_helper.cpp, which clang++ builds (1.6.171): functions whose parameters are const at the
// top, arrays and functions, an inline namespace's functions, objects and classes, a member template's instances and templates
// over a template-id of a value parameter, each unit defining a part and calling the other's
#include "params.h"
#include <cstdio>
static int inc(int x) { return x + 1; }
static void put(const int x, int *p) { *p = x; }
int m_const(const int a, const char *const s, CS c) { return a + s[0] + c.a; }
int m_arr(int a[3], const int b[], A3 c, int d[][2]) { return a[0] + b[1] + c[2] + d[1][1]; }
int m_fn(int f(int), fn_t g, int (*h)(int), void k(const int, int *)) { int r = 0; k(5, &r); return f(1) + g(2) + h(3) + r; }
M::M(const int a, int b[2], fn_t f) : v(a + b[1] + f(1)) {}
int M::m1(const int a, int b[], int f(int)) const { return v + a + b[0] + f(2); }
int M::s1(const char *const a, const char b[]) { return a[0] - b[0]; }
int M::operator()(const S s, S t[1]) const { return v + s.a + t[0].a; }
template <class T> int M::mt(const T a, T b[2], T f(T)) const { return v + (int)a + (int)b[1] + (int)f(a); }
template <class T, int N> int M::ma(T (&a)[N], const T b) { return N * 100 + (int)a[N - 1] + (int)b; }
template int M::mt<int>(const int, int[2], int(int)) const;
template int M::ma<int, 3>(int (&)[3], const int);
namespace lib {
inline namespace v1 { int m_in(int x) { return x + 10; } int m_obj = 21; int MQ::get() const { return w + 1; } int MQ::sq(int x) { return x * x; } int m_e(E e, MQ *q) { return (int)e + q->w; } }
int m_out(int x) { return x + 20; }
namespace deep { inline namespace d2 { int m_dq(int x) { return x + 30; } } }
}
inline namespace top { int m_top(int x) { return x + 40; } }
template <class T, int N> int m_ta(T (&a)[N], Arr<T, N> &b) { return N + (int)a[0] + (int)b.v[N - 1]; }
template <class T, int N> int m_tb(Arr<T, N> *a, Arr<T, 2> &b, Arr<T, N + 1> &c) { return N + (int)a->v[0] + (int)b.v[1] + (int)c.v[N]; }
template <bool B> int m_tc(Bo<B> a, Bo<!B> b) { return (B ? 1 : 2) + a.k * 10 + b.k; }
template int m_ta<int, 3>(int (&)[3], Arr<int, 3> &);
template int m_tb<int, 3>(Arr<int, 3> *, Arr<int, 2> &, Arr<int, 4> &);
template int m_tc<true>(Bo<true>, Bo<false>);
int main() {
  int a[3] = {1, 2, 3}; int d[2][2] = {{4, 5}, {6, 7}}; S s{8}; S t[1] = {{9}};
  H h(1, a, inc); lib::HQ q{6}; Arr<int, 3> a3{{1, 2, 3}}; Arr<int, 2> a2{{4, 5}}; Arr<int, 4> a4{{6, 7, 8, 9}}; Bo<true> bt{2}; Bo<false> bf{3};
  std::printf("%d %d %d\n", h_const(1, "A", s), h_arr(a, a, a, d), h_fn(inc, inc, inc, put));
  std::printf("%d %d %d %d %d %d\n", h.v, h.m1(1, a, inc), H::s1("b", "a"), h(s, t), h.mt(2, a, inc), H::ma(a, 4));
  std::printf("%d %d %d %d %d %d %d %d %d\n", lib::h_in(1), lib::h_obj, q.get(), lib::HQ::sq(3), lib::h_e(lib::E1, &q), lib::h_out(1), lib::deep::h_dq(1), h_top(1), lib::v1::h_in(2));
  std::printf("%d %d %d\n", h_ta(a, a3), h_tb(&a3, a2, a4), h_tc(bt, bf));
  std::printf("%d\n", helper_side());
  return 0;
}
