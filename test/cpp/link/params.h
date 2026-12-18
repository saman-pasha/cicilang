// the declarations that params_helper.cpp (clang++) and params_main.cpp (cicilang++) share (1.6.171): the forms whose
// symbol is made of a parameter's ADJUSTED type, an inline namespace, a member template's instance and a template-id over a
// value parameter. The h_ names and the members of H are the helper's, the m_ names and the members of M are main's
#ifndef PARAMS_H
#define PARAMS_H
struct S { int a; };
typedef int fn_t(int);
typedef int A3[3];
typedef const S CS;
int h_const(const int, const char *const, CS);
int h_arr(int[3], const int[], A3, int[][2]);
int h_fn(int(int), fn_t, int (*)(int), void(const int, int *));
int m_const(const int, const char *const, CS);
int m_arr(int[3], const int[], A3, int[][2]);
int m_fn(int(int), fn_t, int (*)(int), void(const int, int *));
struct H { int v; H(const int, int[2], fn_t); int m1(const int, int[], int(int)) const; static int s1(const char *const, const char[]); int operator()(const S, S[1]) const;
  template <class T> int mt(const T, T[2], T(T)) const; template <class T, int N> static int ma(T (&)[N], const T); };
struct M { int v; M(const int, int[2], fn_t); int m1(const int, int[], int(int)) const; static int s1(const char *const, const char[]); int operator()(const S, S[1]) const;
  template <class T> int mt(const T, T[2], T(T)) const; template <class T, int N> static int ma(T (&)[N], const T); };
extern template int H::mt<int>(const int, int[2], int(int)) const;
extern template int H::ma<int, 3>(int (&)[3], const int);
extern template int M::mt<int>(const int, int[2], int(int)) const;
extern template int M::ma<int, 3>(int (&)[3], const int);
namespace lib {
inline namespace v1 { int h_in(int); int m_in(int); extern int h_obj; extern int m_obj; struct HQ { int w; int get() const; static int sq(int); }; struct MQ { int w; int get() const; static int sq(int); };
  enum E { E0, E1 }; int h_e(E, HQ *); int m_e(E, MQ *); }
int h_out(int); int m_out(int);
namespace deep { inline namespace d2 { int h_dq(int); int m_dq(int); } }
}
inline namespace top { int h_top(int); int m_top(int); }
template <class T, int N> struct Arr { T v[N]; };
template <bool B> struct Bo { int k; };
template <class T, int N> int h_ta(T (&)[N], Arr<T, N> &);
template <class T, int N> int h_tb(Arr<T, N> *, Arr<T, 2> &, Arr<T, N + 1> &);
template <bool B> int h_tc(Bo<B>, Bo<!B>);
template <class T, int N> int m_ta(T (&)[N], Arr<T, N> &);
template <class T, int N> int m_tb(Arr<T, N> *, Arr<T, 2> &, Arr<T, N + 1> &);
template <bool B> int m_tc(Bo<B>, Bo<!B>);
extern template int h_ta<int, 3>(int (&)[3], Arr<int, 3> &);
extern template int h_tb<int, 3>(Arr<int, 3> *, Arr<int, 2> &, Arr<int, 4> &);
extern template int h_tc<true>(Bo<true>, Bo<false>);
extern template int m_ta<int, 3>(int (&)[3], Arr<int, 3> &);
extern template int m_tb<int, 3>(Arr<int, 3> *, Arr<int, 2> &, Arr<int, 4> &);
extern template int m_tc<true>(Bo<true>, Bo<false>);
int helper_side();
#endif
