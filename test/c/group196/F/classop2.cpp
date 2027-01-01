#include <cstdio>
struct P { int *q; void operator+=(int k) const { *q += k; } const P &operator++() const { ++*q; return *this; } void operator++(int) const { *q += 100; } const P &operator=(int k) const { *q = k; return *this; } void operator--() const { --*q; } };
struct R { int v; };
const R &operator-=(const R &r, int k) { printf("free %d\n", k); return r; }
const R &operator++(const R &r) { printf("incr\n"); return r; }
int main() {
    int n = 1; const P p{&n};
    p += 4; printf("%d\n", n); ++p; printf("%d\n", n); p++; printf("%d\n", n); p = 7; printf("%d\n", n); --p; printf("%d\n", n);
    const R r{3}; r -= 5; ++r;
    const P *pp = &p; *pp += 1; printf("%d\n", n); (*pp) = 9; printf("%d\n", n);
}
