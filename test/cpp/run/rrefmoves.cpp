#include <stdio.h>
#include <utility>
#include <tuple>
struct A3 { int x; int &&rr; };
struct H { A3 a; int y; };
A3 mk(int &v) { return A3{4, static_cast<int &&>(v)}; }
int take(A3 a) { return a.x + a.rr; }
int main() {
    int v = 1;
    A3 m{2, static_cast<int &&>(v)};
    A3 n(std::move(m));
    A3 k = static_cast<A3 &&>(n);
    A3 j = mk(v);
    H h{mk(v), 3};
    H g(std::move(h));
    auto t = std::forward_as_tuple(5, v);
    auto t2 = std::move(t);
    printf("%d %d %d %d %d %d\n", k.x, j.x, g.a.x, take(mk(v)), take(std::move(j)), std::get<0>(t2));
    return 0;
}
