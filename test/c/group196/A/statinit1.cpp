// CONSTANT INITIALIZATION ([basic.start.static]/2; 1.6.218): an object of static storage that a constant expression initializes has its value before any code runs
#include <cstdio>
constexpr int sq(int x) { return x * x; }
constexpr double area(double r) { return 3.0 * r * r; }
constexpr long big(int k) { long r = 1; for (int i = 0; i < k; i++) r *= 3; return r; }
extern int a, a2; extern double d; extern long q; extern bool bb; extern const char *p; extern signed char sc; extern unsigned u; extern int cond;
int b = a, b2 = a2; double d2 = d; long q2 = q; bool bb2 = bb; const char *p2 = p; int sc2 = sc; unsigned u2 = u; int cond2 = cond;
constexpr const char *pick(int k) { return k ? "one" : "zero"; }
int rt() { return 4; }
int a = sq(3), a2 = sq(2) + 1;
double d = area(2.0);
long q = big(30);
bool bb = sq(2) == 4;
const char *p = pick(1);
signed char sc = sq(10);
unsigned u = sq(5) - 26;
int cond = sq(1) ? sq(4) : rt();
extern int m; int m0 = m; int m = sq(rt());
static int s = sq(6);
struct P { int x, y; }; constexpr P mk(int k) { return P{k, k + 1}; }
extern P pp; int px = pp.x; P pp = mk(7);
extern int fld; int f0 = fld; int fld = mk(5).y;
int main() {
  static int l = sq(7);
  std::printf("%d %d %g %ld %d %s %d %u %d %d %d %d %d %d\n", b, b2, d2, q2, bb2, p2 ? p2 : "null", sc2, u2, cond2, m0, m, s, px, l);
  std::printf("%d %d\n", f0, fld);
}
