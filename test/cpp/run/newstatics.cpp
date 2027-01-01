// A RECORD'S VALUE WHOSE POINTERS ARE STATIC STORAGE'S, STORED INTO NEW MEMORY (1.6.129; found at 1.6.69): a braced new-expression of an
// aggregate, its braces elided and written, stores a pointer to a global, which outlives the block -- it was `no owner behind'
#include <cstdio>
struct R { int k; int *p; };
struct O { R a; int z; };
int g = 5;
int main() {
    O *o = new O{11, &g, 12};
    std::printf("%d %d %d\n", o->a.k, *o->a.p, o->z);
    delete o;
    O *o2 = new O{{21, &g}, 22};
    std::printf("%d %d %d\n", o2->a.k, *o2->a.p, o2->z);
    delete o2;
    R *r = new R{1, &g};
    std::printf("%d %d\n", r->k, *r->p);
    delete r;
    return 0;
}
