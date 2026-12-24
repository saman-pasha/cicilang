// valid forms that a rule beside them refused: a class template's member over the class itself, a computed goto past its own function's objects,
// a default argument that names the class's enumerator, an override of an `unavailable' function, a scoped enumeration and a member's class in a template
#include <stdio.h>
template <class X> struct Args;
template <class O, class C> struct Ctx { using char_type = C; O out; Args<Ctx> args; };
template <class X> struct Val { using CT = typename X::char_type; union { bool b; CT c; int i; }; };
template <class X> struct Args { Val<X> v; int kind; };
int run(const unsigned char *code) {
    static void *ops[] = { &&op_inc, &&op_dbl, &&op_end };
    int acc = 0; const unsigned char *pc = code;
    goto *ops[*pc++];
op_inc: acc += 1; goto *ops[*pc++];
op_dbl: acc *= 2; goto *ops[*pc++];
op_end: return acc;
}
struct S { int later; friend int fr(S s) { return s.later + 10; } int f() { return g() + R + T; } int g() { return 3; }
           enum { R = 1 }; static constexpr int T = 2; int h(int z = R) { return z; } };
struct V { virtual int f() __attribute__((unavailable("no"))) { return 1; } virtual int g() { return 10; } virtual ~V() {} };
struct W : V { int f() override { return 2; } int g() override { return 20; } };
template <class T> struct Box {
    enum class kind { Small = 1, Big = 9 };
    struct N { T t; } n;
    int rank(kind k) { return k == kind::Small ? sizeof(T) : 10 * sizeof(T); }
    int of(N m) { return m.t + n.t; }
};
struct vtag { }; struct dtag { };
template <class T> struct elem { elem(dtag) { } elem(vtag) : v() { } template <class U> explicit elem(U &&u) : v(u) { } T v; };
struct D : elem<int> { D() : elem<int>(vtag()) { } };
struct Fp { int (*f)(int); };
int main() {
    D d; Fp fp{[](int x) { return x + 1; }}; printf("%d %d\n", d.v, fp.f(2));
    Ctx<int, char> c; c.args.v.c = 'q'; c.args.kind = 2;
    unsigned char p[] = {0, 1, 0, 2};
    S s = {4}; W w; Box<int> b; b.n.t = 5;
    printf("%d %d %d %d %d %d %d %d\n", c.args.v.c, c.args.kind, run(p), s.f() + fr(s), s.h(), w.g(), b.rank(Box<int>::kind::Big), b.of(b.n));
    return 0;
}
