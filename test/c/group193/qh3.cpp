extern "C" int printf(const char *, ...);
constexpr int k = 4; constexpr int tab[3] = {5, 6, 7}; constexpr double cd = 2.5; constexpr int *np = nullptr; namespace n { constexpr int k2 = 6; const int arr[2] = {1, 2}; int x = 3; }
constexpr int cf(int k) { return ::k * 10 + k; } constexpr int ct(int tab) { return ::tab[tab]; } constexpr double cdd(double cd) { return ::cd + cd; } template <int N> struct T { static constexpr int v = N; };
static_assert(cf(1) == 41, ""); static_assert(ct(1) == 6, ""); static_assert(cdd(1) == 3.5, "");
int main() { int k = 1, tab = 2, k2 = 3, x = 8, arr = 1; double cd = 9; int np = 0; constexpr int c = ::k + n::k2; static_assert(c == 10, ""); int b[n::k2]; switch (6) { case n::k2: printf("six\n"); }
 static int st = n::x; decltype(n::x) y = 5; const int &r = n::x; int *p = &n::x; ++*p; printf("%d %d %d %d %d %d %d %d\n", c, (int)sizeof(b), T<n::k2>::v, st, y, r, (int)sizeof n::arr, n::arr[arr]);
 printf("%g %d %d %d %d\n", ::cd, ::tab[tab], cf(k), ct(1), ::np == nullptr); int z = true ? n::x : x; n::x = x; n::x++; auto w = n::x; printf("%d %d %d %d %d %d\n", z, n::x, n::arr[1], w, k2 + np, (int)cd); }
