// the twin of owners3.c over std::unique_ptr, std::shared_ptr, std::weak_ptr, std::any, std::span, std::vector and
// std::string
#include <any>
#include <cstdio>
#include <memory>
#include <span>
#include <string>
#include <utility>
#include <vector>
static std::string word(const char *s) { std::string w = s; w += "-of-the-long-name"; return w; }
static size_t total(std::span<std::string> s) {
    size_t n = 0;
    for (size_t i = 0; i < s.size(); i++) n += s[i].size();
    return n;
}
int main() {
    std::unique_ptr<std::string> u = std::make_unique<std::string>(word("unique"));
    *u += "!";
    printf("unique %s\n", u->c_str());
    u.reset();
    printf("reset %d\n", u == nullptr);
    std::unique_ptr<std::string> v = std::make_unique<std::string>(word("moved"));
    std::unique_ptr<std::string> w = std::move(v);
    printf("moved %s\n", w->c_str());
    std::vector<int> e;
    std::unique_ptr<std::vector<int>> uv = std::make_unique<std::vector<int>>(e);
    uv->push_back(3);
    uv->push_back(4);
    printf("vector %zu\n", uv->size());
    std::unique_ptr<std::string> fo = std::make_unique_for_overwrite<std::string>();
    *fo += "over";
    std::shared_ptr<std::string> so = std::make_shared_for_overwrite<std::string>();
    *so += "shared-over";
    printf("overwrite %s %s\n", fo->c_str(), so->c_str());
    std::shared_ptr<std::string> s = std::make_shared<std::string>(word("shared"));
    std::shared_ptr<std::string> s2 = s;
    std::weak_ptr<std::string> wk = s;
    printf("shared %s %zu\n", s2->c_str(), (size_t)s.use_count());
    s.reset();
    printf("left %s %zu %d\n", s2->c_str(), (size_t)s2.use_count(), wk.expired());
    s2.reset();
    printf("expired %d\n", wk.expired());
    std::any a = word("any");
    std::any b = a;
    std::string ab = std::any_cast<std::string>(b);
    std::any n = 5;
    std::swap(a, n);
    std::string nb = std::any_cast<std::string>(n);
    printf("any %s %s %d\n", ab.c_str(), nb.c_str(), std::any_cast<int>(a));
    n.reset();
    std::vector<int> f;
    f.push_back(7);
    std::any c = f;
    std::vector<int> g = std::any_cast<std::vector<int>>(c);
    printf("any vector %zu %d\n", g.size(), n.has_value());
    std::vector<std::string> names{word("a"), word("bb"), word("ccc")};
    std::span<std::string> sp = names;
    std::span<std::string> tail = sp.subspan(1);
    printf("span %zu %zu %s\n", total(sp), tail.size(), tail[1].c_str());
    return 0;
}
