// references bound through a conversion function to a class derived from theirs (1.6.152): the reference binds the base of
// the derived temporary, which lives as long as it; it bound the converted object's bytes
#include <cstdio>
struct C { int c; C() : c(0) {} C(int x) : c(x) {} ~C() { std::printf("~C %d\n", c); } };
struct E : C { int e; E(int x) : C(x), e(7) {} ~E() { std::printf("~E %d\n", e); } };
struct D { int d; operator E() const { return E(d * 2); } };
struct P { int c; };
struct Q : P { int q; };
struct H { int h; operator Q() const { return Q{{h + 1}, 9}; } };
int main() {
    D d{5};
    { const C &r = d; std::printf("%d\n", r.c); C &&q = d; std::printf("%d\n", q.c); }
    H h{3}; const P &p = h; std::printf("%d\n", p.c);
    std::printf("end\n");
    return 0;
}
