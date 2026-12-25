#include <stdio.h>
template <class... As> int f(As... as) { return (sizeof(as) + ... + 0); }
template <class T, class... As> int g(T t, As... as) { return sizeof(t) * 100 + (sizeof(as) + ... + 0); }
template <class R, class... As> int h(R (*f)(As...), As... as) { return f(as...) + sizeof...(As) * 1000; }
template <class R, class... As> int k(R (*f)(As...), const As &...as) { return f(as...); }
template <class R, class... As, class... Bs> int m(R (*f)(As...), Bs &&...bs) { return f(static_cast<Bs &&>(bs)...); }
template <class... As> int n(int (*)(As...), int (*)(As...)) { return sizeof...(As); }
int a(int x, long y) { return x * 10 + y; } int b(int x, int y) { return x + y; } double z() { return 5; } int s(const char *p, char c) { return p[0] + c; }
int main() { printf("%d %d %d\n", f<long>(1), f<long, char>(1, 2), f<long>(1, 2)); printf("%d %d\n", g<char>(1, 2.0), g<char, char>(1, 2)); printf("%d %d %d\n", h(a, 1, 2L), h(b, 3, 4), h(z)); printf("%d %d %d\n", h(s, "a", 'b'), k(a, 1, 2L), m(a, 'c', 3)); printf("%d\n", n(a, a)); const char *q = "x"; char w = 'c'; printf("%d %d\n", h(s, q, w), h<int, int, long>(a, 1, 2)); }
