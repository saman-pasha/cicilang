extern "C" int printf(const char *, ...);
template <int N> struct T { static constexpr int v = N; }; constexpr int g(unsigned v) { return v > 5; } int main() { int a[g(-1) + 1]; static_assert(g(-1) == 1); printf("%d %d\n", (int)sizeof(a), T<g(-1)>::v); switch (1) { case g(-1): printf("one\n"); } return 0; }
