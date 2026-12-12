#include <stdio.h>
struct Ag { int x; const int &c = 5; };
struct WK { Ag g = Ag{9}; int y = 1; };
struct PP { int *p; int n; };
struct AA { int a[2]; int n; };
int main() {
    WK wk;
    int v = 1; PP pp{&v, 2}; AA aa{{1, 2}, 3};
    const auto [p, n] = pp; *p = 7;
    const auto [a, m] = aa;
    const auto &[q, k] = pp; *q += 1;
    printf("%d %d %d %d %d %d %d\n", wk.g.x, wk.y, v, n, a[1], m, k);
    return 0;
}
