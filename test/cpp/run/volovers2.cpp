// volatile overloads declared in either order, and called through pointers, each chosen by its object (1.6.152): the
// plain object calls the plain overload and the volatile one the volatile overload, whichever comes first
#include <cstdio>
struct R { int f() volatile { return 2; } int f() { return 1; } };
struct A { int f() { return 1; } int f() volatile { return 2; } int g() const volatile { return 3; } };
int main() {
    R r; volatile R vr;
    A a; volatile A v; volatile A *p = &v; A *q = &a;
    std::printf("%d %d\n", r.f(), vr.f());
    std::printf("%d %d %d %d\n", p->f(), q->f(), p->g(), q->g());
    return 0;
}
