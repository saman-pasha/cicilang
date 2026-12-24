extern "C" int printf(const char *, ...);
template <int N> struct Int { static constexpr int v = N; constexpr operator int() const { return N; } constexpr int get() const { return N + 1; } constexpr bool operator==(int o) const { return o == N; } }; struct M { int k; constexpr operator int() const { return 5; } constexpr int rd() const { return k; } };
int main() { auto s = Int<7>(); Int<3> t; M m{2};
 static_assert(s == 7);
 static_assert(t.get() == 4);
 static_assert(int(s) == 7);
 static_assert(m == 5);
 static_assert(s.v == 7);
 int a[t] = {};
 char c[s + t];
 static_assert(sizeof(a) == 12 && sizeof(c) == 10);
 static_assert(!!m);
 constexpr int k = s + t; enum { E = 5 }; switch (12) { case int(m): printf("no\n"); break; case s + m: printf("yes %d %d\n", k, E); }
 }
