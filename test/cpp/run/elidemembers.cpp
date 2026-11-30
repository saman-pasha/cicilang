// Brace elision into a member of an aggregate class (1.6.69, 1.6.70): a local's, a base's, a nested member's and a
// second member's, a function argument's, a new-expression's and a default member initializer's -- the last, which
// 1.6.69's copy OA34 broke with no fixture to tell, assigned its first item to the member record
#include <cstdio>
struct R { int k; int *p; int get() const { return k + (p ? *p : 0); } };
struct O { R a; int z; int sum() const { return a.get() + z; } };
struct B { int x; int *q; };
struct D : B { int y; };
struct H { O o; R r; };
int take(O o) { return o.sum(); }
struct M { O m = { 4, nullptr, 5 }; };
int main() {
    int i = 10; O o = { 1, &i, 2 }; D d = { 3, &i, 4 }; H h = { 1, &i, 2, 3, &i };
    O *np = new O{ 6, &i, 7 }; M mm;
    std::printf("%d %d %d %d %d %d %d\n", o.sum(), d.x + *d.q + d.y, h.o.sum() + h.r.get(), take({ 1, &i, 2 }), np->sum(), mm.m.sum(), (int)sizeof(H));
    delete np; return 0;
}
