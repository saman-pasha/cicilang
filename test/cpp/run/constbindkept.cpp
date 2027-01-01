#include <stdio.h>
#include <utility>
#include <tuple>
#include <map>
struct P { int a; int b; };
struct R { int &r; int v; };
P make() { return P{7, 8}; }
int main() {
    P np{1, 2}; const P cp{3, 4}; int arr[2] = {5, 6}; P ps[2] = {{1, 2}, {3, 4}}; std::pair<int, int> pr(9, 10);
    const auto [u, v] = cp;
    const auto &[x, y] = np;
    const auto [a1, a2] = arr;
    const auto &[b1, b2] = arr;
    const auto &&[c1, c2] = make();
    const auto [f, s] = pr;
    const auto &[f2, s2] = pr;
    auto [m1, m2] = np; m1 = 30;
    auto &[n1, n2] = np; n1 = 31;
    auto &&[o1, o2] = np; o2 = 32;
    int sum = 0;
    for (const auto &[k, w] : ps) sum += k + w;
    for (const auto [k, w] : ps) sum += k * w;
    for (auto &[k, w] : ps) k += 100;
    if (const auto [i1, i2] = np; i1) sum += i2;
    int z = 40; R rr{z, 41};
    const auto [q1, q2] = rr; q1 = 42;
    std::map<int, int> mp = {{1, 2}};
    for (const auto &[k, w] : mp) sum += k + w;
    std::tuple<int, double> tp(3, 2.5);
    const auto &[t1, t2] = tp;
    printf("%d %d %d %d %d %d %d %d %d %d\n", u + v, x + y, a1 + a2, b1 + b2, c1 + c2, f + s, f2 + s2, m1 + m2, np.a, np.b);
    printf("%d %d %d %d %d %d\n", sum, ps[0].a, z, q2, t1, (int)t2);
    return 0;
}
