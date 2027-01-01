#include <cstdio>
const char *g = __func__;
struct S { const char *a = __func__; S(const char *q = __func__) : b(__func__), c(q), d{__PRETTY_FUNCTION__} {} const char *b, *c, *d; static const char *st(const char *x = __PRETTY_FUNCTION__) { return x; } };
template <class T> struct U { const char *m = __func__; const char *n; U() : n(__func__) {} };
int main() { S s; U<int> u; printf("[%s] [%s] [%s] [%s] [%s] [%s] [%s] [%s]\n", g, s.a, s.b, s.c, s.d, S::st(), u.m, u.n); }
