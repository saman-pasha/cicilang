#include <stdio.h>
struct R { int &r; int v; };
struct C { int &r; int v; C(int &a) : r(a), v(1) {} };
int main() {
    int z = 40;
    const R cr{z, 41};
    cr.r = 5;
    const C cc(z);
    cc.r += 2;
    auto &a = cr.r; a++;
    auto &b = cc.r; b++;
    const R *p = &cr; p->r += 10;
    auto &pa = p->r; pa++;
    printf("%d\n", z);
    return 0;
}
