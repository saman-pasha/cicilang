// built by clang++: what params_main.cpp calls, and calls of what it defines (1.6.171)
#include "params.h"
static int inc(int x) { return x + 1; }
static void put(const int x, int *p) { *p = x; }
int h_const(const int a, const char *const s, CS c) { return a + s[0] + c.a; }
int h_arr(int a[3], const int b[], A3 c, int d[][2]) { return a[0] + b[1] + c[2] + d[1][1]; }
int h_fn(int f(int), fn_t g, int (*h)(int), void k(const int, int *)) { int r = 0; k(5, &r); return f(1) + g(2) + h(3) + r; }
H::H(const int a, int b[2], fn_t f) : v(a + b[1] + f(1)) {}
int H::m1(const int a, int b[], int f(int)) const { return v + a + b[0] + f(2); }
int H::s1(const char *const a, const char b[]) { return a[0] - b[0]; }
int H::operator()(const S s, S t[1]) const { return v + s.a + t[0].a; }
template <class T> int H::mt(const T a, T b[2], T f(T)) const { return v + (int)a + (int)b[1] + (int)f(a); }
template <class T, int N> int H::ma(T (&a)[N], const T b) { return N * 100 + (int)a[N - 1] + (int)b; }
template int H::mt<int>(const int, int[2], int(int)) const;
template int H::ma<int, 3>(int (&)[3], const int);
namespace lib {
inline namespace v1 { int h_in(int x) { return x + 10; } int h_obj = 21; int HQ::get() const { return w + 1; } int HQ::sq(int x) { return x * x; } int h_e(E e, HQ *q) { return (int)e + q->w; } }
int h_out(int x) { return x + 20; }
namespace deep { inline namespace d2 { int h_dq(int x) { return x + 30; } } }
}
inline namespace top { int h_top(int x) { return x + 40; } }
template <class T, int N> int h_ta(T (&a)[N], Arr<T, N> &b) { return N + (int)a[0] + (int)b.v[N - 1]; }
template <class T, int N> int h_tb(Arr<T, N> *a, Arr<T, 2> &b, Arr<T, N + 1> &c) { return N + (int)a->v[0] + (int)b.v[1] + (int)c.v[N]; }
template <bool B> int h_tc(Bo<B> a, Bo<!B> b) { return (B ? 1 : 2) + a.k * 10 + b.k; }
template int h_ta<int, 3>(int (&)[3], Arr<int, 3> &);
template int h_tb<int, 3>(Arr<int, 3> *, Arr<int, 2> &, Arr<int, 4> &);
template int h_tc<true>(Bo<true>, Bo<false>);
int helper_side() {
  int a[3] = {1, 2, 3}; int d[2][2] = {{4, 5}, {6, 7}}; S s{8}; S t[1] = {{9}};
  M m(1, a, inc); lib::MQ q{6}; Arr<int, 3> a3{{1, 2, 3}}; Arr<int, 2> a2{{4, 5}}; Arr<int, 4> a4{{6, 7, 8, 9}}; Bo<true> bt{2}; Bo<false> bf{3};
  return m_const(1, "A", s) + m_arr(a, a, a, d) + m_fn(inc, inc, inc, put) + m.v + m.m1(1, a, inc) + M::s1("b", "a") + m(s, t) + m.mt(2, a, inc) + M::ma(a, 4)
         + lib::m_in(1) + lib::m_obj + q.get() + lib::MQ::sq(3) + lib::m_e(lib::E1, &q) + lib::m_out(1) + lib::deep::m_dq(1) + m_top(1) + lib::v1::m_in(2)
         + m_ta(a, a3) + m_tb(&a3, a2, a4) + m_tc(bt, bf);
}
