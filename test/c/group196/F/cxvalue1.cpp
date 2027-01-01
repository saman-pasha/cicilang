extern "C" int printf(const char *, ...);
struct S { int v; constexpr S(int x) : v(x) {} constexpr operator int() const { return v; } friend constexpr S operator+(S a, S b) { return S(a.v + b.v); } };
constexpr S s(3); constexpr int a = s, c = (s + s).v; constexpr double dd = s; static_assert(a + c == 9 && dd == 3); int arr[a];
constexpr int k[] = {3, 7, 2}; constexpr const int *big(const int *a, const int *b) { const int *r = a; for (; a != b; ++a) if (*r < *a) r = a; return r; }
constexpr const int *m = big(k, k + 3), *e = k + 3; static_assert(*m == 7 && e - m == 2 && m == &k[1]); constexpr const int &rr = k[2]; constexpr const int *pr = &rr; static_assert(rr == 2 && pr == k + 2);
struct N { const char *s; int n; const int *p; }; constexpr const char *skip(const char *s) { while (*s == ' ') ++s; return s; } constexpr N nn{skip("  hi"), 3, m}; static_assert(nn.s[0] == 'h' && *nn.p == 7); constexpr const char *t = skip(" abc"); static_assert(t[1] == 'b');
template <int V> struct T { static constexpr int v = V; }; enum { en = *m };
int g(int x) { switch (x) { case *m: return 1; case rr: return 2; } return 3; }
int main() { static constexpr int q[] = {1, 5, 2}; constexpr const int *z = big(q, q + 3); static_assert(z - q == 1 && *z == 5); constexpr S l(4); constexpr int la = l; int lar[la]; { constexpr int k[] = {9}; constexpr const int *w = m; static_assert(*w == 7); printf("%d %d\n", *w, k[0]); }
  printf("%d %d %d %d %s %d %d %s\n", (int)sizeof(arr), *m, rr, *pr, nn.s, nn.n, *nn.p, t); printf("%d %d %d %d %d %d\n", T<*m>::v, en, g(7), g(2), *z, (int)sizeof(lar)); return 0; }
