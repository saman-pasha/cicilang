extern "C" int printf(const char *, ...); using size_t = decltype(sizeof 0);
template <size_t N> struct Fixed { char s[N]{}; constexpr Fixed(const char (&a)[N]) { for (size_t i = 0; i < N; i++) s[i] = a[i]; } constexpr size_t size() const { return N - 1; } };
template <Fixed F> struct Name { static constexpr size_t len = F.size(); static const char *c() { return F.s; } }; template <Fixed F> constexpr auto operator""_n() { return Name<F>{}; } template <Fixed F> constexpr Name<F> operator""_m() { return {}; }
int main() { auto n = "hello"_n; printf("%s %zu\n", n.c(), n.len); auto m = "abc"_m; printf("%zu %zu\n", m.len, "xy"_n.len); }
