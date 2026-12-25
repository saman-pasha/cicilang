#include <cstdio>
int c(int n) { typedef int T[n]; auto l = [] { T a; a[0] = 1; return (int)sizeof(T) + a[0]; }; n = 40; return l(); }
int d(int n) { using T = int[n][3]; n = 7; auto l = [&] { T a; a[1][2] = n; return (int)sizeof(a) + a[1][2]; }; return l(); }
template <class A> int e(int n) { typedef A T[n]; n = 1; T a, *p = &a; a[2] = 5; return (int)sizeof(*p) + (int)(*p)[2]; }
template <int N> int g() { typedef char U[N]; U u = "ab"; const int m = 3; using V = long[m]; V v = {1, 2, 3}; return (int)sizeof(U) + u[1] + (int)v[2]; }
struct K { int m; int h() { typedef short T[m + 1]; m = 0; T t; t[2] = 3; return (int)sizeof t + t[2]; } };
constexpr int w(int n) { typedef int T[3]; T t = {n, n, n}; return t[2]; }
int main() { K k{4}; static_assert(w(4) == 4); std::printf("%d %d %d %d %d %d\n", c(3), d(2), e<double>(3), e<char>(4), g<5>(), k.h()); 
  for (int i = 1; i < 4; i++) { typedef int T[i]; T t; t[i - 1] = i; if (i == 2) continue; std::printf("%d ", (int)sizeof t + t[i - 1]); } std::puts(""); }
