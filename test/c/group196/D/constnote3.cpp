// a local, an extern, a floating, a volatile object and a call in a constant (1.6.196)
int n = 1;
const int m = n;
const int k = 3;
constexpr int z = 0;
int f(int x) {
  int l = 2;
  const int cl = x;
  static_assert(cl == 1, "a");
  return 0;
}
extern int e;
extern const int ce;
static_assert(e, "c");
static_assert(ce, "c");
double d = 1.0;
static_assert(1 + (int)d, "c");
static_assert(k == 3 && n, "c");
int g(int);
static_assert(g(1), "c");
volatile const int v = 3;
static_assert(v, "c");
const double cd = 2;
static_assert((int)cd == 2, "c");
