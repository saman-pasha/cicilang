// the classes, functions and objects of a namespace that hold an instance: named by their path, and two of one name (1.6.214)
#include <vector.pl>
#include <string.pl>
#include <optional.pl>
#include <map.pl>
extern "C" int printf(const char *, ...);
namespace app { enum class kind { a, b }; struct item { string name; int n; kind k; }; class store { vector<int> ids; string title; map<int, int> m; public: explicit store(const char *t) : title(t) {} void add(int x) { push(ids, x); m[x] = x * 2; } int find(int x) const { for (int y : ids) if (y == x) return 1; return 0; } const string &name() const { return title; } int total() const { int s = 0; for (const auto &[k, v] : m) s += v; return s; } };
 inline store make(const char *t, int n) { store s(t); for (int i = 0; i < n; i++) s.add(i); return s; }
 namespace detail { int count(const vector<int> &v) { return (int)len(v); } struct deep { store s; deep() : s("deep") {} }; }
 int use() { vector<int> v = [int; 1, 2, 3]; return detail::count(v); } }
int nh2(); int nh4(); int nq(); int main() { nh2(); nh4(); nq(); app::store s = app::make("abc", 4); s.add(9); printf("%s %d %d %d\n", c_str(s.name()), s.total(), s.find(9), s.find(7)); app::item it; it.name = "x"; append(it.name, "yz"); it.n = 3; it.k = app::kind::b; printf("%s %d %d\n", c_str(it.name), it.n, (int)it.k); printf("%d\n", app::use()); app::detail::deep d; d.s.add(3); printf("%s %d\n", c_str(d.s.name()), d.s.total());
 { using namespace app; store t("q"); t.add(1); item u; u.name = clone(it.name); printf("%d %s\n", t.total(), c_str(u.name)); } namespace ad = app::detail; ad::deep e; e.s.add(5); printf("%d\n", e.s.total()); app::item arr[2]; append(arr[1].name, "k"); printf("%d\n", (int)len(arr[1].name)); return 0; }
namespace a { struct H { vector<int> v; }; } namespace b { struct H { string s; int n; H() : n(4) {} }; } struct H { int z; };
namespace a { namespace b { struct H { map<int, int> m; }; } int f() { b::H h; h.m[3] = 4; H g; push(g.v, 1); return h.m[3] + (int)len(g.v); } }
int nh2() { a::H x; push(x.v, 1); ::a::H xx; push(xx.v, 2); push(x.v, xx.v[0]); b::H y; append(y.s, "abc"); H z; z.z = 3; a::b::H w; w.m[1] = 2; printf("%d %d %d %d %d %d\n", (int)len(x.v), (int)len(y.s), y.n, z.z, w.m[1], a::f()); return 0; }
namespace n4 { struct H { vector<int> v; int k; }; struct B { string s; virtual ~B() {} virtual int id() const { return 1; } }; }
struct A { n4::H h; int z; }; struct M { n4::H h; vector<int> w; A a[2]; }; struct D : n4::B { vector<int> x; int id() const override { return 2; } }; struct E : n4::H { int y; };
int nh4() { A a; push(a.h.v, 1); M m; push(m.h.v, 2); push(m.w, 3); push(m.a[1].h.v, 4); push(m.a[1].h.v, 4); D d; append(d.s, "abc"); push(d.x, 1); n4::B *b = new D; append(b->s, "q"); E e; push(e.v, 4); e.k = 3; printf("%d %d %d %d %d %d %d %d %d\n", (int)len(a.h.v), (int)len(m.h.v), m.w[0], (int)len(m.a[1].h.v), (int)len(m.a[0].h.v), (int)len(d.s), b->id(), (int)len(b->s), (int)len(e.v)); delete b; return 0; }
namespace nq_ { vector<int> v; int k; namespace m { vector<int> w; } }
struct Sq { static vector<int> v; };
vector<int> Sq::v;
vector<int> gq;
int nq() { push(nq_::v, 4); push(nq_::m::w, 5); push(nq_::m::w, 6); push(Sq::v, 7); push(::gq, 8); push(::nq_::v, 9); printf("%d %d %d %d %d\n", (int)len(nq_::v), nq_::m::w[1], (int)len(Sq::v), gq[0], ::nq_::v[1]); for (int x : nq_::m::w) printf("%d\n", x); nq_::v[0] = 3; printf("%d\n", nq_::v[0]); return 0; }
