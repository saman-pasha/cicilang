constexpr int g(int n) { int x = n; x += 3; return x; }
constexpr int k(int n) { return n + 3; }
static_assert(g(4) + 5 == 12);
static_assert(k(4) + 5 == 12);
constexpr int d1 = k(4) + 5; static_assert(d1 == 12);
constexpr int d2 = g(4) + 5; static_assert(d2 == 12);
constexpr int d3 = -g(4); static_assert(d3 == -7);
constexpr int d4 = g(4) * g(1); static_assert(d4 == 28);
constexpr int d5 = g(g(4)); static_assert(d5 == 10);
constexpr int d6 = g(4) > 3 ? 1 : 2; static_assert(d6 == 1);
constexpr bool d7 = g(4) > 3 && g(1) == 4; static_assert(d7);
constexpr long d8 = g(4) + 5L; static_assert(d8 == 12);
enum { e1 = g(4) + 5 }; static_assert(e1 == 12);
int arr[g(4) + 5]; static_assert(sizeof arr == 48);
int main() { constexpr int l1 = g(4) + 5; static_assert(l1 == 12); int a[g(4) + 5]; const int l2 = g(4) + 5; static_assert(l2 == 12); switch (12) { case g(4) + 5: return sizeof a; } }
struct P { int k; double d; constexpr P(int a) : k(a), d(a * 1.5) {} constexpr int twice() const { int x = k; x *= 2; return x; } constexpr operator int() const { return k; } };
constexpr P mkp(int n) { P p(n); p.k += 1; return p; }
constexpr int m1 = mkp(4).k; static_assert(m1 == 5);
constexpr int m2 = mkp(4).k + 5; static_assert(m2 == 10);
constexpr double m3 = mkp(4).d + 0.5; static_assert(m3 == 6.5);
constexpr int m4 = mkp(4).twice() + mkp(1).twice(); static_assert(m4 == 14);
constexpr int m5 = mkp(4) + 1; static_assert(m5 == 6);
constexpr unsigned char m6 = g(4) + 5; static_assert(m6 == 12);
constexpr unsigned m7 = g(4) - 5u; static_assert(m7 == 2);
constexpr long long m8 = (long long)g(4) << 40; static_assert(m8 == 7696581394432LL);
constexpr int m9 = (g(4), g(5)); static_assert(m9 == 8);
constexpr const char *s1 = "hello"; constexpr char m10 = s1[g(-2)]; static_assert(m10 == 'e');
constexpr int tab[3] = {g(1), g(2) + 1, g(3) * 2}; static_assert(tab[1] == 6 && tab[2] == 12);
constexpr int m11 = tab[g(-2)] + 1; static_assert(m11 == 7);
template <int N> struct A { static constexpr int v = g(N) + 1; int a[v]; }; static_assert(A<2>::v == 6 && sizeof(A<2>) == 24);
const int m12 = g(4) + 5; static_assert(m12 == 12); static const long m13 = g(1) + 1; static_assert(m13 == 5);
constexpr float m14 = g(4) + 0.25f; static_assert(m14 == 7.25f);
constexpr bool m15 = !g(4); static_assert(!m15);
