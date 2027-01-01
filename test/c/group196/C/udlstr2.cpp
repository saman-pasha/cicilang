using size_t = decltype(sizeof 0);
template <size_t N> struct Fixed { char s[N]{}; constexpr Fixed(const char (&a)[N]) { for (size_t i = 0; i < N; i++) s[i] = a[i]; } constexpr size_t size() const { return N - 1; } };
template <Fixed F> struct Name { static constexpr size_t len = F.size(); };
template <Fixed F> constexpr Name<F> operator""_m() { return {}; }
int main() { return "hello"_m.len + operator""_m<"abc">().len; }
