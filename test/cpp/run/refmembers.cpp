#include <stdio.h>
int gi = 3;
struct A2 {
    int x;
    const int &c = 5;
    int &&rr = 6;
    int &g = gi;
    int &me = x;
    A2() : x(1), c(gi), rr(static_cast<int &&>(gi)) {}
    A2(A2 &&o) = default;
};
struct A3 {
    int x = 2;
    int &&rr;
    const int &c;
    A3(int &&a, const int &b) : rr(static_cast<int &&>(a)), c(b) {}
};
struct Ag { int x; const int &c = 5; int &&rr = 6; int &me = x; };
Ag make() { return Ag{4}; }
void dirty() { volatile long a[64]; for (int i = 0; i < 64; i++) a[i] = 1; }   // the frame that fresh() takes next holds no pointer
int fresh() { Ag g{2}; g.rr++; return g.rr + g.c; }
int main() {
    int x = 50; int c = 60;
    A2 a; A2 b(static_cast<A2 &&>(a));
    Ag g{2}; g.me = 7; Ag h{}; Ag k = make();
    int v = 8; A3 m(static_cast<int &&>(v), v); A3 n(static_cast<A3 &&>(m));
    printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", a.c, a.rr, a.g, a.me, b.c, b.rr, g.x, g.c, g.rr, h.x, x + c, k.x, n.rr, n.c);
    dirty(); printf("%d\n", fresh());
    return 0;
}
