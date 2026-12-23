template <class F> int call(F f) { return f(); }
struct B { virtual int v() = 0; virtual ~B() {} };
template <class T> struct D : B { T t; int v() { static int n; return t.k() + ++n; } };
static int g1 = call([] { return 4; });
static int late() { return call([] { return 2; }); }
static int deep() { return [] { return [] { static int n = 7; return ++n; }(); }(); }
static int loc() { struct L { int k() { return 50; } }; static D<L> d; B *b = &d; return b->v(); }
int other() { return g1 + 10 * late() + 100 * deep() + 10000 * loc(); }
