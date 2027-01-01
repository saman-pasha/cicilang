#include <cstdio>
template <int N> int from(const char *const (&rows)[N]) { int n = 0; for (int i = 0; i < N; i++) for (int j = 0; rows[i][j]; j++) n += rows[i][j] == '#'; return n; }
struct G { template <int N> static int of(const char *const (&rows)[N]) { return N + rows[0][0]; } template <int N> int m(const int (&r)[N]) const { return N * r[1]; } int m(const char *const &p) { return p[0]; } };
int f(const char *const (&r)[2]) { return r[1][0]; } int f(const int *const &p) { return *p; } int f(int) { return 9; }
struct P { int a; int : 8; int b; int t() const { return a + b; } }; int k(P p) { return p.t(); } int k(const int &) { return 1; }
int main() { int i = 5; G g; printf("%d %d %d %d\n", from({"#.#", ".#"}), G::of({"A", "B", "C"}), g.m({1, 2, 3}), g.m({"Z"})); printf("%d %d %d %d %d\n", f({"a", "b"}), f({&i}), f({1}), k({3, 4}), k({5})); }
