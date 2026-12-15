// the twin of borrows2.c over std::list, std::forward_list, std::array, std::set, std::tuple, std::variant,
// std::unique_ptr, std::shared_ptr, std::weak_ptr and std::span of const char *
#include <array>
#include <cstdio>
#include <forward_list>
#include <list>
#include <memory>
#include <set>
#include <span>
#include <tuple>
#include <variant>
#include <vector>
static const char text[] = "abcdefgh";
struct tell {
    void operator()(int x) const { printf("int %d\n", x); }
    void operator()(const char *s) const { printf("text %s\n", s); }
};
int main() {
    char local[16] = "local";
    std::list<const char *> l;
    l.push_back(text + 2); l.push_front(local); l.push_back("lit");
    printf("list:");
    for (const char *p : l) printf(" %s", p);
    printf(" | %zu\n", l.size());
    std::forward_list<const char *> fl;
    fl.push_front(local); fl.push_front(text + 5);
    printf("forward_list: %s\n", fl.front());
    std::array<const char *, 3> a = {local, text, "lit"};
    printf("array: %s %s %s\n", a[0], a[1] + 3, a[2]);
    std::set<const char *> s;
    s.insert(text + 4); s.insert(text + 1); s.insert(text + 6); s.insert(text + 1);
    printf("set:");
    for (const char *p : s) printf(" %c", *p);
    printf(" | %zu\n", s.size());
    std::tuple<const char *, int> t = {local, 3};
    printf("tuple: %s %d\n", std::get<0>(t), std::get<1>(t));
    std::variant<int, const char *> v;
    v.emplace<1>(local);
    std::visit(tell{}, v);
    v.emplace<0>(9);
    std::visit(tell{}, v);
    std::unique_ptr<const char *> u = std::make_unique<const char *>(local);
    printf("unique: %s\n", *u);
    std::shared_ptr<const char *> sh = std::make_shared<const char *>(text + 6);
    std::weak_ptr<const char *> wk = sh;
    printf("shared: %s %ld %d\n", *sh, sh.use_count(), (int)wk.expired());
    std::vector<const char *> names;
    names.push_back(local); names.push_back(text + 7);
    std::span<const char *> sp = names;
    printf("span: %zu %s %s\n", sp.size(), sp[0], sp[1]);
    return 0;
}
