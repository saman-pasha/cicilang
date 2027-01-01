#include <stdio.h>
struct AA { int a[2]; int n; };
int main() {
    AA aa{{1, 2}, 3};
    auto [a, n] = aa; a[0] = 5; n = 6;
    auto &[b, m] = aa; b[1] = 7;
    const auto [c, k] = aa;
    printf("%d %d %d %d %d %d %zu %zu %d\n", aa.a[0], aa.a[1], aa.n, a[0], n, m, sizeof(a), sizeof(b), c[1] + k);
    return 0;
}
