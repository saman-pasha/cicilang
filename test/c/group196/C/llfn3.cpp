extern "C" int printf(const char *, ...);
struct S { int v; __attribute__((noinline)) int a() const { return v; } [[gnu::cold]] int b(); [[clang::always_inline]] static int c(int x) { return x; } __attribute__((noinline)) S(int x) : v(x) { } [[gnu::noinline]] ~S() { } [[gnu::noinline]] int operator+(int k) { return v + k; } };
int S::b() { return v + 1; }
template <class T> [[gnu::noinline]] T t(T x) { return x; }
template <class T> struct V { [[gnu::noinline]] T g(T x) { return x; } };
namespace n { __attribute__((noinline)) static int k(int x) { return x; } inline __attribute__((noinline)) int j(int x) { return x; } }
int main() { S s(4); V<int> v; auto l = [](int x) __attribute__((noinline)) { return x; }; printf("%d %d %d %d %d %d %d %d %d\n", s.a(), s.b(), S::c(3), s + 2, t(5), v.g(6), n::k(7), n::j(8), l(9)); }
