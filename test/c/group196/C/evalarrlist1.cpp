// a braced list for a reference to an array in a constant evaluation: a function's, a constructor's, a template's deduced one
constexpr int f(const int (&x)[2]) { return x[1]; } static_assert(f({1, 2}) == 2);
struct K { int v; constexpr K(const int (&x)[2]) : v(x[1]) {} }; constexpr K k({1, 5}); static_assert(k.v == 5);
struct M { int a[2]{}; constexpr M(const int (&x)[2]) { for (unsigned i = 0; i < 2; i++) a[i] = x[i]; } }; constexpr M m({1, 2}); static_assert(m.a[1] == 2);
template <unsigned R, unsigned C, class T = double> struct Mat { T a[R][C]{}; constexpr Mat(const T (&x)[R][C]) { for (unsigned i = 0; i < R; i++) for (unsigned j = 0; j < C; j++) a[i][j] = x[i][j]; } constexpr T tr() const { return a[0][0] + a[1][1]; } };
constexpr Mat<2, 2, int> w({{1, 2}, {3, 4}}); static_assert(w.tr() == 5); template <class T, unsigned N> constexpr T last(const T (&x)[N]) { return x[N - 1]; } static_assert(last({1, 2, 9}) == 9 && last({1.5, 2.5}) == 2.5);
int main() { K z({3, 4}); M n({7, 8}); return z.v + n.a[0] + w.tr() - 16; }
