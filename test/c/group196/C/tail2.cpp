#include <cstdio>
struct S { long v; long up(int n) { if (n == 0) return v; v++; [[clang::musttail]] return dn(n - 1); } long dn(int n) { if (n == 0) return v; v += 2; [[clang::musttail]] return up(n - 1); } static int st(int n) { if (!n) return 5; [[clang::musttail]] return st(n - 1); } };
template <class T> T tt(int n, T a) { if (n == 0) return a; [[clang::musttail]] return tt<T>(n - 1, a + 1); }
int &rf(int n, int &r) { if (!n) return r; r++; [[clang::musttail]] return rf(n - 1, r); }
int main() { S s{0}; int k = 0; std::printf("%ld %d %ld %g %d\n", s.up(3000001), S::st(3000000), tt<long>(3000000, 2L), tt(3000000, 0.5), rf(3000000, k)); }
