// members that the program's own header defines out of their class are emitted, as clang++ emits them; a call of one and the
// class's table named a symbol that no unit defined (1.6.149)
#include <cstdio>
#include "hdrmembers.h"
static int through(const Ink *p) { return p->a() + p->b(); }
int main() {
    Nv n(6); Ink ik(3); geo::Pt p{4, 5}; Tick t(8);
    std::printf("%d %d %d %d %d %d %d\n", n.a(), n.z(), n.over(2), n.over(0.5), Nv::twice(21), through(&ik), p.sum());
    return 0;
}
