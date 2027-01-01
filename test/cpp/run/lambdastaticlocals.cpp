// A STATIC LOCAL THAT A LAMBDA'S BODY NAMES IS REACHED WITH NO CAPTURE (1.6.132; [expr.prim.lambda.capture]/7): under `[]', which
// was `use of undeclared identifier 'n''; under `[=]', which copied the static, so a later read met an old value; under `[&]';
// two statics in one lambda, a closure returned out of its function, a member function's, a function template's, one a static
// per instance, a static local reference, and a block's static anonymous union's member, which needs no capture either
#include <cstdio>
static union { int gi; float gf; };
struct Counted { int v; static int copies; Counted(int v) : v(v) {} Counted(const Counted &o) : v(o.v) { copies++; } };
int Counted::copies = 0;
static int f() { static int n = 0; auto g = [] { return ++n; }; return g(); }
static int byval() { static int n = 10; auto g = [=] { return n; }; n += 5; return g(); }
static int byref() { static int n = 20; int k = 1; auto g = [&] { n += k; return n; }; return g(); }
static int twice() { static int a = 1; static long b = 2; auto g = [](int x) { a += x; b += a; return (int)b; }; return g(3); }
static auto maker() { static int n = 100; return [] { return ++n; }; }
static int viaref() { static int n = 10; static int &r = n; auto g = [] { return ++r; }; return g(); }
static int count() { static union { int calls; char raw[4]; }; auto bump = [] { return ++calls; }; return bump(); }
struct S { int m() { static int calls = 0; auto g = [this] { return ++calls + k; }; return g(); } int k = 1000; };
template <class T> static T tf(T x) { static T acc = 0; auto g = [x] { acc += x; return acc; }; return g(); }
int main() {
    std::printf("%d %d %d %d %d %d\n", f(), f(), byval(), byval(), byref(), byref());
    auto m1 = maker();
    auto m2 = maker();
    S s;
    std::printf("%d %d %d %d %d %d %d\n", twice(), twice(), m1(), m2(), s.m(), s.m(), tf(5) + tf(5));
    gi = 7;
    auto g = [] { return gi; };
    std::printf("%.1f %d %d %d %d %d\n", tf(1.5) + tf(1.5), viaref(), viaref(), count(), count(), g());
    /* a constant static is read by its value, and its closure converts to a pointer to a function */
    static const int K = 3;
    static constexpr int M = 4;
    auto f = [] { int a[K] = {1, 2, 3}; return a[K - 1] + M; };
    auto sw = [](int v) { switch (v) { case K: return 1; default: return 0; } };
    int (*fp)() = f;
    std::printf("%d %d %d\n", f(), sw(3), fp());
    /* a floating constant and a constant aggregate's member too */
    static constexpr double H = 0.5;
    struct P { int x, y; };
    static constexpr P pt = { 4, 9 };
    double (*hp)(double) = [](double v) { return v * H; };
    int (*pp)() = [] { return pt.x + pt.y; };
    std::printf("%.2f %d\n", hp(3.0), pp());
    /* a static that a block's automatic object hides is no static there: the inner name is captured, by copy */
    static int n = 100;
    {
        int n = 1;
        auto byname = [n] { return n + 1; };
        auto bydefault = [=] { return n + 2; };
        n = 50;
        std::printf("%d %d", byname(), bydefault());
    }
    auto outer = [] { return ++n; };
    std::printf(" %d %d\n", outer(), n);
    /* a static of a class under `[=]' is not copied: its copy constructor does not run */
    static Counted sc(7);
    auto cl = [=] { return sc.v; };
    sc.v = 8;
    std::printf("%d %d\n", cl(), Counted::copies);
    return 0;
}
