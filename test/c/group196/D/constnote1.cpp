// clang++'s notes of a constant that is none: variables, a case, a template's own (1.6.196)
int n = 1;
const int m = n;
const int k = 3;
constexpr int z = 0;
static_assert(k / z, "b");
static_assert(m, "b");
static_assert(k == 3 && n, "c");
static_assert(k == 3 ? m : n, "c");
static_assert(k == 4 || -n, "c");
enum { Q = n * 2 };
int f(int x) {
  switch (x) { case k: return 0; case n: return 1; }
  return 0;
}
int g(double d) { static_assert(d > 1.0, "c"); static_assert(k == 3, "d"); return 1; }
struct S { static const int n = 5; static_assert(n == 5, ""); enum { R = n }; int b : n; };
template <int N> struct T { static_assert(N > 0, ""); enum { U = N / 1 }; };
T<3> t;
