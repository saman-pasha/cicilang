// INSTANCES IN C++ (1.6.214): members made of their initializers, member functions' and lambdas' values, `auto', a condition's
// object, new and delete, the program's own operator and function beside the type macro's, visit of a callable
#include <cstdio>
#include <string.pl>
#include <optional.pl>
#include <vector.pl>
#include <variant.pl>
#include <bitset.pl>
#include <pair.pl>
struct rec { int n; string name; vector<int> v; rec(int k, const char *s) : n(k), name(s), v([1, 2, 3]) {} rec(string t); int total(); string both(const string &x) { string r = name + x; return r; } };
rec::rec(string t) : n(7), name(t), v{4, 5} { }
int rec::total() { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s + (int)len(name + name); }
struct rec2 { int n = 1; string name = "def"; optional<int> o{5}; vector<int> w = {1, 2}; optional<int> none; };
struct rec3 { optional<int> o; string s; rec3(int k) : o{k}, s{"in"} {} };
struct bag { vector<int> items; void add(int x) { push(items, x); } vector<int> out() { vector<int> r = clone(items); push(r, 9); return r; } bool same(const bag &o) { return items == o.items; }
  void take(const bag *o) { for (size_t i = 0; i < len(o->items); i++) push(items, at(o->items, i)); } };
struct holder { vector<int> v; int n; };
struct point { int x, y; };
static string mk() { return "mk"; }
static optional<int> next(int &k) { if (k > 2) return nullopt; return k++; }
bool operator==(const optional<int> &a, const optional<int> &b) { printf("mine "); return has_value(a) == has_value(b); }
static void insert(vector<int> &v, point p) { push(v, p.x + p.y); }
struct shower { double operator()(int x) const { return x; } double operator()(const string &x) const { return 100 + (double)len(x); } };
int main() {
    rec r(3, "abc"); printf("%s %zu %d\n", c_str(r.name), len(r.v), r.total()); rec t(mk()); printf("%s %zu %d %s\n", c_str(t.name), len(t.v), t.total(), c_str(t.both("+")));
    rec2 q; printf("%s %d %zu %d\n", c_str(q.name), value(q.o), len(q.w), has_value(q.none)); rec3 z(8); printf("%d %s\n", value(z.o), c_str(z.s));
    bag b, c; b.add(1); b.add(2); printf("%zu %zu %d\n", len(b.out()), len(b.items), b.same(b)); c.take(&b); printf("%d\n", c.same(b)); auto v = b.out(); printf("%zu\n", len(v));
    auto f = [](int k) { vector<int> x; push(x, k); push(x, k); return x; }; auto g = f(4); printf("%zu %zu\n", len(g), len(f(2)));
    auto h = [](string s) -> string { return s + "!"; }; printf("%s\n", c_str(h("lam")));
    if (string s = mk(); len(s) == 2) printf("two\n"); int k = 0; while (optional<int> o = next(k)) printf("%d ", value(o)); if (optional<int> o = next(k)) printf("some\n"); else printf("none\n");
    { char *g = (char *)malloc(sizeof(holder)); if (!g) return 1; for (size_t i = 0; i < sizeof(holder); i++) g[i] = 7; free(g); } { own holder *p = new holder; push(p->v, 3); printf("%zu %d\n", len(p->v), p->n); delete p; } { own string *p = new string("abc"); printf("%s\n", c_str(*p)); delete p; } { own vector<int> *p = new vector<int>{1, 2}; printf("%zu\n", len(*p)); drop(*p); delete p; }
    optional<int> x = 1, y = 2; printf("%d\n", x == y); point e = {1, 2}; insert(v, e); insert(v, 0, 7); printf("%zu %d\n", len(v), v[0]);
    variant<int, string> w = 3, u = "abc"; shower sh; printf("%g %g %g\n", visit(sh, w), visit(sh, u), visit([](auto &x) { return sizeof x == sizeof(int) ? 1.5 : 2.5; }, w));
    variant<int, int> i(in_place_index<1>, 4); bitset<8> m("1011", 2), n(mk() + "11", 2), l("abba", 3, 'a', 'b'); printf("%zu %zu %zu %zu\n", index(i), count(m), count(n), count(l)); string s3(3, 'x'), s2("abcdef", 2); vector<int> vn(2), vx(3, 7); printf("%s %s %zu %d\n", c_str(s3), c_str(s2), len(vn), vx[2]);
    printf("%d %d %zu %d %s\n", pair<double, long>{1, 2} == pair<double, long>{1, 2}, (pair<double, long>){1, 2} == (pair<double, long>){1, 3}, len(vector<int>{1, 2, 3}), *optional<int>(5), c_str(string("fun"))); try { string s = mk() + "x"; throw 1; } catch (int) { printf("caught\n"); }
    vector<vector<int> > vv = [[1], [2, 3]]; printf("%zu %zu\n", len(vv), len(vv[1]));
    return 0;
}
