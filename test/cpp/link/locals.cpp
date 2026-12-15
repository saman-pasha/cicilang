// local classes' and closures' members by clang++'s Itanium names (1.6.148): clang++ and cicilang++ each build this unit
// with -c, and the symbols of local names, `_ZZ', that the two objects define are one set: a local class's constructor,
// destructor and members, const and not, a closure's call operator, const and mutable, its conversion to a pointer to a
// function and its static invoker, in a free function and in a namespace's
int f(int a) {
    struct Loc { int b; Loc(int k) : b(k) {} ~Loc() {} int get() { return b; } bool eq(const Loc &o) const { return b == o.b; } };
    Loc l(a), m(a);
    auto g = [](int k) { return k * 2; };
    auto h = [a](int k) mutable { return a += k; };
    int (*p)(int) = g;
    return l.get() + l.eq(m) + g(1) + h(2) + p(3);
}
namespace ns {
int nf() { struct In { int q() const { return 3; } }; auto z = []() { return 4; }; int (*zp)() = z; return In().q() + z() + zp(); }
}
