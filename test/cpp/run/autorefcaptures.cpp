#include <stdio.h>
struct P { int a; int b; };
struct W { P p; int get() const { auto &r = p.a; auto &[x, y] = p; return r + x + y; } };
int main() {
    int v = 3; P p{1, 2};
    auto f = [v, p] { auto &r = v; auto &q = p.b; auto &[x, y] = p; return r + q + x + y; };
    auto g = [v]() mutable { auto &r = v; r++; return r; };
    W w{{4, 5}};
    printf("%d %d %d\n", f(), g(), w.get());
    return 0;
}
