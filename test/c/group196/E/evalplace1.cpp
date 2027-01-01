extern "C" int printf(const char *, ...);
struct S { int v; int a[3]; constexpr S *self() { return this; } constexpr int *arr() { return a; } constexpr S &me() { return *this; } };
constexpr int f() { S s{1, {2, 3, 4}}; s.self()->v = 5; s.self()->a[1] += 10; s.arr()[2]++; (s.arr() + 1)[-1] = 20; s.me().v *= 2; *s.arr() += 1; return s.v * 10000 + s.a[0] * 100 + s.a[1] + s.a[2]; }
static_assert(f() == 102118);
template <int R, int C> struct Mat {
  int m[R][C];
  constexpr int *operator[](int i) { return m[i]; }
  constexpr const int *operator[](int i) const { return m[i]; }
  constexpr Mat<C, R> t() const { Mat<C, R> r{}; for (int i = 0; i < R; i++) for (int j = 0; j < C; j++) r[j][i] = m[i][j]; return r; }
  static constexpr Mat id() { Mat r{}; for (int i = 0; i < R; i++) r[i][i] = 1; return r; }
  template <int K> constexpr Mat<R, K> operator*(const Mat<C, K> &o) const { Mat<R, K> r{}; for (int i = 0; i < R; i++) for (int j = 0; j < K; j++) for (int k = 0; k < C; k++) r.m[i][j] += m[i][k] * o.m[k][j]; return r; }
};
template <class M> constexpr M power(M b, unsigned e) { M r = M::id(); for (; e; e >>= 1, b = b * b) if (e & 1) r = r * b; return r; }
constexpr Mat<2, 3> a{{{1, 2, 3}, {4, 5, 6}}};
static_assert(a.t()[2][1] == 6 && (a * a.t())[1][1] == 77);
constexpr Mat<2, 2> fib{{{1, 1}, {1, 0}}};
constexpr auto f10 = power(fib, 10);
static_assert(f10[0][1] == 55);
int main() { printf("%d %d %d\n", f(), a.t()[0][1], power(fib, 7)[0][1]); }
