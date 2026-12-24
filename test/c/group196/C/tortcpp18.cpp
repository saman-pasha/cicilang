// expression templates, a fixed vector, constexpr matrices
extern "C" int printf(const char *, ...);
template <class L, class R, class Op> struct Bin { const L &l; const R &r; constexpr double operator[](int i) const { return Op::ap(l[i], r[i]); } static constexpr int n = L::n; };
struct Add { static constexpr double ap(double a, double b) { return a + b; } }; struct Mul { static constexpr double ap(double a, double b) { return a * b; } };
template <int N> struct Vec { static constexpr int n = N; double v[N]; constexpr double operator[](int i) const { return v[i]; } constexpr double &operator[](int i) { return v[i]; }
  template <class E> constexpr Vec &operator=(const E &e) { for (int i = 0; i < N; i++) v[i] = e[i]; return *this; } };
template <class L, class R> constexpr Bin<L, R, Add> operator+(const L &l, const R &r) { static_assert(L::n == R::n, "sizes"); return {l, r}; }
template <class L, class R> constexpr Bin<L, R, Mul> operator*(const L &l, const R &r) { return {l, r}; }
template <int R, int C> struct Mat { double a[R][C]{}; constexpr double *operator[](int i) { return a[i]; } constexpr const double *operator[](int i) const { return a[i]; } };
template <int R, int K, int C> constexpr Mat<R, C> mul(const Mat<R, K> &x, const Mat<K, C> &y) { Mat<R, C> z; for (int i = 0; i < R; i++) for (int j = 0; j < C; j++) for (int k = 0; k < K; k++) z[i][j] += x[i][k] * y[k][j]; return z; }
constexpr Mat<2, 2> ident() { Mat<2, 2> m; for (int i = 0; i < 2; i++) m[i][i] = 1; return m; }
constexpr Mat<2, 2> fibm{{{1, 1}, {1, 0}}};
constexpr Mat<2, 2> pw(Mat<2, 2> b, int e) { Mat<2, 2> r = ident(); while (e) { if (e & 1) r = mul(r, b); b = mul(b, b); e >>= 1; } return r; }
static_assert(pw(fibm, 10)[0][1] == 55);
int main() {
  Vec<3> a{{1, 2, 3}}, b{{4, 5, 6}}, c{}; c = a + b * a; printf("%g %g %g\n", c[0], c[1], c[2]);
  constexpr auto m = pw(fibm, 20); printf("%g %g\n", m[0][0], m[1][1]);
  Mat<2, 3> p{{{1, 2, 3}, {4, 5, 6}}}; Mat<3, 1> q{{{1}, {2}, {3}}}; auto r = mul(p, q); printf("%g %g %zu\n", r[0][0], r[1][0], sizeof r);
}
