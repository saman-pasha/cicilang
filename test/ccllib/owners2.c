/* the rest of the containers of owners (1.6.142; the owner's decision of 2026-12-14, CCLLIB.md's decision 2): a type
   macro's C text is trusted for its elements over lists, forward lists, arrays, optionals, pairs, tuples and variants
   of strings and vectors -- front, at, value and pop move an element out, an erase, a clear, a reset and a resize that
   shrinks drop it, a copy is its type's clone --, and a literal's elements move into their container. The twin moves
   out where C does */
#include <stdio.h>
#include <list.pl>
#include <forward_list.pl>
#include <array.pl>
#include <optional.pl>
#include <pair.pl>
#include <tuple.pl>
#include <variant.pl>
#include <vector.pl>
#include <map.pl>
#include <string.pl>
static vector<int> row(int a, int b) { vector<int> v; push(v, a); push(v, b); return v; }
static string word(const char *s) { string w = s; append(w, "-of-the-long-name"); return w; }
static void show_list(const char *what, const list<string> *l) {
    printf("%s:", what);
    for (size_t p = begin(l); p != end(l); p = next(l, p)) printf(" [%s]", c_str((*l)[p]));
    printf(" | %zu\n", len(l));
}
static void show_flist(const char *what, const forward_list<string> *l) {
    printf("%s:", what);
    for (size_t p = begin(l); p != end(l); p = next(l, p)) printf(" [%s]", c_str((*l)[p]));
    printf("\n");
}
static void show_array(const char *what, const array<string, 3> *a) {
    printf("%s:", what);
    for (size_t i = 0; i < 3; i++) printf(" [%s]", c_str((*a)[i]));
    printf("\n");
}
static void show_row(const vector<int> *v) {
    printf(" (");
    for (size_t i = 0; i < len(*v); i++) printf(i ? " %d" : "%d", (*v)[i]);
    printf(")");
}
static void tell_int(const int *x) { printf("int %d\n", *x); }
static void tell_string(const string *s) { printf("string %s\n", c_str(*s)); }
int main(void) {
    list<string> l = [word("b"), word("a")];
    push(l, word("c"));
    push_front(l, word("d"));
    show_list("l", &l);
    list<string> lc = clone(l);
    string f = front(l);
    printf("front %s, left [%s]\n", c_str(f), c_str(l[begin(l)]));
    erase(l, begin(l));
    string z = pop(lc);
    printf("pop %s\n", c_str(z));
    sort(lc);
    insert(lc, begin(lc), 2, word("e"));
    printf("unique %zu\n", unique(lc));
    show_list("lc", &lc);
    splice(l, end(l), lc);
    show_list("l", &l);
    show_list("lc", &lc);
    printf("removed %zu\n", remove(l, word("a")));
    resize(l, 2);
    show_list("l", &l);
    clear(l);
    forward_list<string> fl = [word("x"), word("y")];
    push_front(fl, word("w"));
    forward_list<string> fc = clone(fl);
    string w = pop_front(fl);
    erase_after(fc, begin(fc));
    printf("pop_front %s\n", c_str(w));
    show_flist("fl", &fl);
    show_flist("fc", &fc);
    array<string, 3> a = [word("p"), word("q")];
    array<string, 3> ac = clone(a);
    string x = at(a, 1);
    fill(ac, word("r"));
    show_array("a", &a);
    show_array("ac", &ac);
    printf("x %s, eq %d, lt %d\n", c_str(x), a == ac, a < ac);
    swap(a, ac);
    show_array("a", &a);
    optional<string> o;
    emplace(o, word("o"));
    optional<string> oc = clone(o);
    string ov = value(o);
    string oc2 = value_or(oc, word("none"));
    printf("optional %s, left [%s], copy %s\n", c_str(ov), c_str(o.value), c_str(oc2));
    reset(o);
    printf("has %d %d\n", has_value(o), has_value(oc));
    pair<string, vector<int>> p = {word("pair"), row(1, 2)};
    pair<string, vector<int>> pc = clone(p);
    push(pc.second, 3);
    printf("pair %s", c_str(p.first));
    show_row(&p.second);
    show_row(&pc.second);
    printf(" %d\n", p == pc);
    tuple<string, int, vector<int>> t = {word("tuple"), 7, row(4, 5)};
    tuple<string, int, vector<int>> tc = clone(t);
    t._0 = word("again");
    printf("tuple %s %s %d", c_str(get<0>(t)), c_str(get<0>(tc)), get<1>(tc));
    show_row(&tc._2);
    printf("\n");
    variant<int, string> v;
    (void)emplace<1>(v, word("variant"));
    variant<int, string> vc = clone(v);
    visit<tell>(v);
    (void)emplace<0>(v, 4);
    visit<tell>(v);
    visit<tell>(vc);
    vector<string> names = [word("n1"), word("n2")];
    map<int, string> m = [1: word("m1"), 2: word("m2")];
    vector<vector<int>> rows = [row(1, 1), row(2, 2)];
    printf("literals %zu %s %s %zu\n", len(names), c_str(names[1]), c_str(m[2]), len(rows[1]));
    return 0;
}
