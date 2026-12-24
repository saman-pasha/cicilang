#include <vector>
#include <string>
#include <cstdio>
#include <memory>
struct S { typedef long *pointer; using vt = long; using ft = float; pointer get(); vt *data(); pointer f; vt one(); vt n; ft fl(); struct In { int a; }; In in(); In ii; enum E { A }; E e(); };
typedef struct { int a; } An;
int g1(int *);
int g2(S::vt *);
int main() {
    std::vector<long> v(2); std::string s("ab"); S q;
    printf("%d\n", v.size());
    printf("%d\n", s.size());
    printf("%d %s\n", q.one(), q.get());
    printf("%d\n", q.n);
    printf("%d\n", v[0]);
    printf("%d\n", v.front());
    printf("%d\n", q.fl());
    printf("%s\n", v.data());
    printf("%d\n", *q.get());
    printf("%d\n", q.data()[1]);
    printf("%d\n", q.data() + 1);
    printf("%d\n", q.e());
    std::vector<long>::size_type k = 3; printf("%d\n", k);
    S::vt k2 = 3; printf("%d\n", k2);
    for (auto x : v) printf("%d\n", x);
    auto w = v.size(); printf("%d\n", w);
}
