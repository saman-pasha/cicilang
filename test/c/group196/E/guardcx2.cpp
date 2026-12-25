// static assertions that do not hold and constants that a type needs, over every road of the constant evaluation (1.6.219)
struct P { int x, y; int a[3]; constexpr int sum() const { return x + y + a[0] + a[2]; } }; struct Q { int v; constexpr Q(int i) : v(i) {} constexpr Q(const Q &) = default; };
constexpr int g[4] = {1, 2, 3, 4}; constexpr const int *gp = g + 1; constexpr const int *gn = nullptr; constexpr const int &gr = g[2]; constexpr P gq{1, 2, {3, 4, 5}}; constexpr const P *pp = &gq; constexpr const int *pa = gq.a; constexpr int m[2][3] = {1, 2, 3, 4, 5, 6}; constexpr char s[] = "abc"; constexpr char t2[2][4] = {"xyz", "uv"}; constexpr const char *cs = s + 1;
struct St { static const int arr[3]; static constexpr const int *p = nullptr; static constexpr int z = g[3]; }; const int St::arr[3] = {7, 8, 9}; struct Hp { const int *q; int n; }; constexpr Hp hp{g + 1, 2}; constexpr Q mk(int i) { return Q(i); } constexpr Q gm = mk(4); constexpr Q gc = gm; constexpr int two(int i) { int l[2][2] = {i, 2, 3, 4}; char c[4] = "hi"; return l[1][0] + c[1] + l[0][0]; }
static_assert(*gp == 3);
static_assert(gp == nullptr);
static_assert(gn != nullptr);
static_assert(gn);
static_assert(!gp);
static_assert(gr == 2);
static_assert(&gr == g + 1);
static_assert(pp->x == 2);
static_assert(pa[2] == 4);
static_assert(m[1][0] == 3);
static_assert(t2[1][0] == 'v');
static_assert(*cs == 'c');
static_assert(St::p != nullptr);
static_assert(hp.q == nullptr);
static_assert(hp.q[0] == 1);
static_assert(gm.v == 5);
static_assert(gc.v == 5);
static_assert(two(5) == 3);
static_assert(cs == s);
static_assert(hp.q);
static_assert(0 == hp.q);
int main() { constexpr const int *lp = g; constexpr const int &lr = g[1]; constexpr Hp lh{g + 3, 1};
  static_assert(*lp == 2);
  static_assert(lp == nullptr);
  static_assert(lr == 1);
  static_assert(lh.q[0] == 1);
  static_assert(!lp);
}
