#include <cstdio>
template <class T, unsigned N> constexpr unsigned len(T (&)[N]) { return N; }
struct S { const char *a; S(const char *f = __func__) : a(f) {} const char *m() { auto x = __func__; auto &y = __func__; static_assert(sizeof y == 2); return x; } ~S() { static const char *const n = __func__; puts(n); } };
int main() { S s("q"); constexpr auto k = len(__func__); char b[sizeof __func__] = {}; auto *p = &__func__; const auto &r = __FUNCTION__; printf("%s %u %zu %zu %zu %s\n", s.m(), k, sizeof b, sizeof *p, sizeof r, *p); }
