// the twin of owners2.c over std::list, std::forward_list, std::array, std::optional, std::pair, std::tuple,
// std::variant, std::vector, std::map and std::string; it moves an element out where the C program's front, at, value
// and pop do
#include <algorithm>
#include <array>
#include <cstdio>
#include <forward_list>
#include <list>
#include <map>
#include <optional>
#include <string>
#include <tuple>
#include <utility>
#include <variant>
#include <vector>
static std::vector<int> row(int a, int b) { return std::vector<int>{a, b}; }
static std::string word(const char *s) { std::string w = s; w += "-of-the-long-name"; return w; }
static void show_list(const char *what, const std::list<std::string> &l) {
    printf("%s:", what);
    for (const std::string &s : l) printf(" [%s]", s.c_str());
    printf(" | %zu\n", l.size());
}
static void show_flist(const char *what, const std::forward_list<std::string> &l) {
    printf("%s:", what);
    for (const std::string &s : l) printf(" [%s]", s.c_str());
    printf("\n");
}
static void show_array(const char *what, const std::array<std::string, 3> &a) {
    printf("%s:", what);
    for (size_t i = 0; i < 3; i++) printf(" [%s]", a[i].c_str());
    printf("\n");
}
static void show_row(const std::vector<int> &v) {
    printf(" (");
    for (size_t i = 0; i < v.size(); i++) printf(i ? " %d" : "%d", v[i]);
    printf(")");
}
struct tell {
    void operator()(const int &x) const { printf("int %d\n", x); }
    void operator()(const std::string &s) const { printf("string %s\n", s.c_str()); }
};
int main() {
    std::list<std::string> l{word("b"), word("a")};
    l.push_back(word("c"));
    l.push_front(word("d"));
    show_list("l", l);
    std::list<std::string> lc = l;
    std::string f = std::move(l.front());
    l.front().clear();
    printf("front %s, left [%s]\n", f.c_str(), l.front().c_str());
    l.erase(l.begin());
    std::string z = std::move(lc.back());
    lc.pop_back();
    printf("pop %s\n", z.c_str());
    lc.sort();
    lc.insert(lc.begin(), 2, word("e"));
    printf("unique %zu\n", lc.unique());
    show_list("lc", lc);
    l.splice(l.end(), lc);
    show_list("l", l);
    show_list("lc", lc);
    printf("removed %zu\n", l.remove(word("a")));
    l.resize(2);
    show_list("l", l);
    l.clear();
    std::forward_list<std::string> fl{word("x"), word("y")};
    fl.push_front(word("w"));
    std::forward_list<std::string> fc = fl;
    std::string w = std::move(fl.front());
    fl.pop_front();
    fc.erase_after(fc.begin());
    printf("pop_front %s\n", w.c_str());
    show_flist("fl", fl);
    show_flist("fc", fc);
    std::array<std::string, 3> a{word("p"), word("q")};
    std::array<std::string, 3> ac = a;
    std::string x = std::move(a.at(1));
    a.at(1).clear();
    ac.fill(word("r"));
    show_array("a", a);
    show_array("ac", ac);
    printf("x %s, eq %d, lt %d\n", x.c_str(), a == ac, a < ac);
    std::swap(a, ac);
    show_array("a", a);
    std::optional<std::string> o;
    o.emplace(word("o"));
    std::optional<std::string> oc = o;
    std::string ov = std::move(*o);
    o->clear();
    std::string oc2 = oc.has_value() ? std::move(*oc) : word("none");
    if (oc) oc->clear();
    printf("optional %s, left [%s], copy %s\n", ov.c_str(), o->c_str(), oc2.c_str());
    o.reset();
    printf("has %d %d\n", o.has_value(), oc.has_value());
    std::pair<std::string, std::vector<int>> p{word("pair"), row(1, 2)};
    std::pair<std::string, std::vector<int>> pc = p;
    pc.second.push_back(3);
    printf("pair %s", p.first.c_str());
    show_row(p.second);
    show_row(pc.second);
    printf(" %d\n", p == pc);
    std::tuple<std::string, int, std::vector<int>> t{word("tuple"), 7, row(4, 5)};
    std::tuple<std::string, int, std::vector<int>> tc = t;
    std::get<0>(t) = word("again");
    printf("tuple %s %s %d", std::get<0>(t).c_str(), std::get<0>(tc).c_str(), std::get<1>(tc));
    show_row(std::get<2>(tc));
    printf("\n");
    std::variant<int, std::string> v;
    v.emplace<1>(word("variant"));
    std::variant<int, std::string> vc = v;
    std::visit(tell{}, v);
    v.emplace<0>(4);
    std::visit(tell{}, v);
    std::visit(tell{}, vc);
    std::vector<std::string> names{word("n1"), word("n2")};
    std::map<int, std::string> m{{1, word("m1")}, {2, word("m2")}};
    std::vector<std::vector<int>> rows{row(1, 1), row(2, 2)};
    printf("literals %zu %s %s %zu\n", names.size(), names[1].c_str(), m[2].c_str(), rows[1].size());
    return 0;
}
