extern "C" int printf(const char *, ...);
static int dd, uu; struct T { int v; T(int x = 0) : v(x) { ++uu; } T(const T &o) : v(o.v) { ++uu; } ~T() { ++dd; } T &operator=(const T &o) { v = o.v + 1; return *this; } }; struct Dm { int a = 3, b = 4; }; struct Pl { int a, b; }; struct Vt { virtual int f() { return 9; } int k; };
typedef struct { Dm d; int y; } TD; typedef struct Tg { Dm d; int y; } TG, *PG; typedef struct { T t[2]; Pl p; } TA; typedef struct { Pl p; int k; } TP; typedef struct { Vt v; } TV; typedef struct { struct { T t; } in; } TN;
struct H { typedef struct { T x; int y; } In; In i; struct { Dm d; } u; struct { Pl p; } w; In mk(int k) { In r = {T(k), k}; return r; } };
template <class X> struct G { typedef struct { X x; int k; } Nd; Nd n; Nd *next; G() : n{X(5), 6}, next(nullptr) {} };
static void say(const char *n) { printf("%s u%d d%d\n", n, uu, dd); uu = dd = 0; }
TD gtd; static struct { Dm d; } gs = {{7}}; struct { T t; int k; } go = {T(8), 9}, go2;
int sum(const TD &t) { return t.d.a + t.d.b + t.y; } TA mka() { TA a = {{T(1), T(2)}, {3, 4}}; return a; } void byval(TA a) { a.t[0].v = 5; }
int main() { say("g"); printf("%d %d %d %d\n", gtd.d.a, gs.d.a, gs.d.b, go.t.v);
 { TD a; TG b = {{1, 2}, 3}; PG p = &b; TG c = b; printf("%d %d %d\n", sum(TD{{1}, 2}), p->d.b, c.y + a.d.b); } say("d");
 { TA a = mka(); TA b = a; TA c; c = a; byval(a); printf("%d %d %d\n", b.t[1].v, c.t[0].v, a.p.b); TA arr[2]; } say("a");
 { TP a = {{1, 2}, 3}; TP b = a; printf("%d\n", b.p.b); TV v; Vt &r = v.v; printf("%d\n", r.f()); TN n; n.in.t.v = 4; TN m = n; printf("%d\n", m.in.t.v); } say("n");
 { H h; h.i.x.v = 2; printf("%d %d\n", h.u.d.a, h.mk(6).x.v); H::In q = h.i; H *ph = new H; delete ph; printf("%d\n", q.x.v); } say("h");
 { G<T> g; G<int> f; printf("%d %d\n", g.n.x.v, f.n.x); } say("t");
 { typedef struct { T x; } L; L a, b; struct { T y; int z; } c, d = {T(3), 4}; auto e = d; printf("%d %d\n", d.y.v, e.z); typedef struct Lt { Dm d; } LT; LT z; struct Lt w; printf("%d %d\n", z.d.a, w.d.b); auto l = [] { typedef struct { T a; } LL; LL k; return k.a.v; }; l(); } say("b");
 return 0; }
