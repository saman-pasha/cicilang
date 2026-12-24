/* BRACED LISTS OVER INSTANCES (1.6.214): a list makes the object of its values, where it filled the instance's own fields;
   the instances inside a struct's and an array's list; a value at file scope, in a block's static object and in an array of
   static storage */
#include <stdio.h>
#include <string.pl>
#include <optional.pl>
#include <vector.pl>
#include <map.pl>
#include <pair.pl>
#include <variant.pl>
struct rec { optional<int> o; int n; string name; int a[2]; };
struct out { struct rec r; vector<int> v[2]; int z; };
optional<int> g = 5; string gs = "abc"; vector<int> gv = {4, 5, 6}; struct rec gr = {7, 8, "gr", {1, 2}}; string ga[] = {"x", "yy"}; vector<int> gz[3]; static pair<string, int> gp = {"key", 9};
static size_t grow(int k) { static string s = "ab"; static vector<int> b[2]; static vector<int> w = [1, 2]; for (int i = 0; i < k; i++) { push(s, 'x'); push(b[1], i); } return len(s) * 100 + len(b[1]) * 10 + len(w); }
static int runs(void) { static int n; return ++n; }
static int once(void) { static optional<int> o = runs(); return *o; }
int main(void) {
    optional<int> a = {5}, e = {0}, f = {}; vector<int> v = {3, 4}; string s = {"lit"}; map<int, int> m = {{1, 10}, {2, 20}}; pair<int, double> p = {1, 2.5};
    printf("%d %d %d %zu %s %d %g\n", *a, has_value(e), has_value(f), len(v), c_str(s), m[2], p.second);
    struct rec r = {5, 3, "abc", {1, 2}}, q = {.n = 3, .name = "q"}, u = {{6}, 1, {"u"}, 7, 8}; optional<int> b[3] = {5, 6};
    printf("%d %d %s %d|%d %d %s|%d %s %d|%d %d %d\n", *r.o, r.n, c_str(r.name), r.a[1], has_value(q.o), q.n, c_str(q.name), *u.o, c_str(u.name), u.a[1], *b[0], *b[1], has_value(b[2]));
    struct out x = {5, 3, "in", 1, 2, {{1, 2}, {3}}, 9}, y = {.r.name = "y", .v[1] = {4, 5}, .z = 2}; printf("%d %s %d %zu %zu %d|%s %zu %zu %d\n", *x.r.o, c_str(x.r.name), x.r.a[1], len(x.v[0]), len(x.v[1]), x.z, c_str(y.r.name), len(y.v[0]), len(y.v[1]), y.z);
    printf("%d %s %zu %d %s %d %zu %s %zu %s\n", *g, c_str(gs), len(gv), *gr.o, c_str(gr.name), gr.a[1], sizeof ga / sizeof ga[0], c_str(ga[1]), len(gz[2]), c_str(gp.first)); push(gz[2], 1); printf("%zu\n", len(gz[2]));
    printf("%zu %zu\n", grow(1), grow(2)); printf("%d %d %d\n", once(), once(), once());
    string t[] = {"one", "three", "x"}; printf("%zu %zu\n", sizeof t / sizeof t[0], len(t[1])); printf("%d %zu\n", *(optional<int>){8}, len((vector<int>){1, 2, 3}));
    vector<string> w = ["a", "bb"]; map<int, optional<int> > mo = [1: 5, 2: 6]; vector<optional<int> > vo = [1, 2]; map<string, int> ms = ["k": 1, "l": 2]; printf("%zu %d %d %d\n", len(w[1]), *mo[2], *vo[1], ms["l"]);
    variant<int, string> z = {"v"}; r = (struct rec){1, 2, "again"}; printf("%zu %s %d\n", index(z), c_str(r.name), *r.o);
    own vector<int> *h = (vector<int> *)malloc(sizeof *h); if (!h) return 1; printf("%zu\n", len(*h)); push(*h, 1); vector_int_drop(h); free(h);
    return 0;
}
