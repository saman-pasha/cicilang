#include <cstdio>
#include "names.h"
int triple(int x) { return 3 * x; }
namespace geo { long perim(long w, long h) { return 2 * (w + h); } }
int Acc::get() const { return n * 10; }
int Acc::made(int a, int b) { return a * b; }
int Acc::lv() & { return n + 300; }
int main() {
    Acc a{4};
    Pt t = pick(1.5);
    std::printf("%d %g %d %d %d %d %d %g %d\n", twice(4), twice(1.5), geo::area(3, 5), geo::in::depth(), a.add(2), a.get(), helper_calls(2), t.d, pick(3).v);
    std::printf("%d %d %d\n", a.lv(), Acc{5}.rv(), helper_refs(7));
    return 0;
}
