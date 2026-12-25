extern "C" int printf(const char *, ...);
template <class T> struct dn { static constexpr int k = 0; }; template <> struct dn<int> { static constexpr int k = 1; }; template <> struct dn<int *> { static constexpr int k = 2; };
#define A(X) __attribute__((X)) inline int f_##X() { return 1; } template <int I> int g_##X() { return dn<decltype(f_##X())>::k; }
A(always_inline) A(noinline) A(cold) A(hot) A(flatten) A(const) A(pure) A(used) A(unused) A(warn_unused_result) A(nothrow) A(noduplicate) A(no_instrument_function)
__attribute__((weak)) int w() { return 1; } __attribute__((section("zz"))) int s() { return 1; } __attribute__((visibility("hidden"))) int v() { return 1; }  __attribute__((weak, always_inline)) int wa();
[[gnu::always_inline]] inline int *q() { return nullptr; } [[nodiscard]] int nd(); __attribute__((target("sse4.2"))) int t(); int ta() { return 1; } __attribute__((minsize)) int ms();
template <class T> auto d1(T t) { auto x = t; return x; }
template <class T> int k0(T) { return dn<T>::k; }
int main() { printf("%d%d%d%d%d%d%d%d%d%d%d%d%d ", g_always_inline<0>(), g_noinline<0>(), g_cold<0>(), g_hot<0>(), g_flatten<0>(), g_const<0>(), g_pure<0>(), g_used<0>(), g_unused<0>(), g_warn_unused_result<0>(), g_nothrow<0>(), g_noduplicate<0>(), g_no_instrument_function<0>());
  printf("%d%d%d%d%d %d%d%d%d\n", dn<decltype(w())>::k, dn<decltype(s())>::k, dn<decltype(v())>::k, dn<decltype(wa())>::k, dn<decltype(q())>::k, dn<decltype(nd())>::k, dn<decltype(t())>::k, dn<decltype(ta())>::k, dn<decltype(ms())>::k);
  auto x = f_always_inline(); auto y = ta(); printf("%d%d%d\n", dn<decltype(x)>::k, dn<decltype(y)>::k, dn<decltype(d1(w()))>::k); printf("%d%d%d\n", k0(w()), k0(q()), k0(f_always_inline())); }
