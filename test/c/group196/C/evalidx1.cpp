extern "C" int printf(const char *, ...);
template <int R, int C> struct M { double a[R][C]{}; int n = 0; constexpr double *operator[](int i) { return a[i]; } constexpr const double *operator[](int i) const { return a[i]; } constexpr M *self() { return this; } };
template <int R, int K, int C> constexpr M<R, C> mul(const M<R, K> &x, const M<K, C> &y) { M<R, C> z; for (int i = 0; i < R; i++) for (int j = 0; j < C; j++) for (int k = 0; k < K; k++) z[i][j] += x[i][k] * y[k][j]; return z; }
constexpr M<2, 2> f{{{1, 1}, {1, 0}}};
static_assert(mul(f, f).a[0][0] == 2); static_assert(mul(f, f)[1][1] == 1);
constexpr M<2, 2> ident() { M<2, 2> m; for (int i = 0; i < 2; i++) m[i][i] = 1; m.self()->n = 4; m.self()->n++; return m; }
constexpr M<2, 2> pw(M<2, 2> b, int e) { M<2, 2> r = ident(); while (e) { if (e & 1) r = mul(r, b); b = mul(b, b); e >>= 1; } return r; }
static_assert(pw(f, 10)[0][1] == 55 && ident().n == 5);
constexpr int *at(int *p, int i) { return p + i; }
constexpr int g() { int v[4] = {1, 2, 3, 4}; at(v, 1)[1] = 9; at(v, 0)[0]++; (v + 1)[0] *= 5; ++(v + 2)[1]; return v[0] * 1000 + v[1] * 100 + v[2] * 10 + v[3]; }
static_assert(g() == 3095);
int main() { constexpr auto m = pw(f, 20); printf("%g %g %d\n", m[0][0], m[1][1], g()); }
