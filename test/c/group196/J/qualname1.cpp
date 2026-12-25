namespace n { int x; namespace m { } struct S { static int s; int b; }; }
namespace e { }
struct R { int a; } gr;
int f1() { return n::y; }
int f2() { n::y = 1; return n::g(1) + n::x; }
int f3() { return n::T::u + n::m::y; }
int g1 = n::y;
int f4() { return e::eq; }
int f5() { return nosuch::x + nosuch2::y + nosuch3::g(1); }
int f6() {
    nosuch::x;
    nosuch::x a;
    nosuch::T *b;
    nosuch::f(1);
    nosuch::g::h();
    &nosuch::k;
    return nosuch::z;
}
int f7(R s, R *p) {
    s::a;
    p::a;
    s::g(1);
    int a;
    a::b;
    a::b(2);
    f6::x;
    return gr::a;
}
int f8() { ::nosuch = 1; ::nosuch2(1); return ::nosuch + ::nosuch3(1); }
int nosuch::f() { return 1; }
int nosuch::x = 1;
nosuch::nosuch() { }
nosuch::~nosuch() { }
void nosuch::g(int a) { nosuch2 b; }
int f9() { return zz; }
