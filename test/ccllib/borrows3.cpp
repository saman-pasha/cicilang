// the twin of borrows3.c over std::
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <utility>
#include <vector>
#include <unordered_set>
struct text_hash { size_t operator()(const char *s) const { unsigned long h = 5381; while (*s) h = h * 33 + (unsigned char)*s++; return h; } };
struct text_eq { bool operator()(const char *a, const char *b) const { return strcmp(a, b) == 0; } };
static size_t count_x(const char *a, const char *b) {
    std::vector<const char *> v;
    v.push_back(a); v.push_back(b);
    size_t n = 0;
    for (size_t i = 0; i < v.size(); i++) n += v[i][0] == 'x';
    return n;
}
static void fill(std::vector<const char *> *v, const char *a) { v->push_back(a); }
static std::vector<const char *> with_lit(const char *a) {
    std::vector<const char *> v;
    v.push_back(a); v.push_back("lit");
    return v;
}
int main(int argc, char **argv) {
    (void)argv;
    char *s = strdup("heap");
    std::vector<const char *> v;
    v.push_back(s); v.push_back("lit");
    printf("last use: %zu %s %s\n", v.size(), v[0], v[1]);
    v.clear();
    free(s);
    v.push_back("again");
    printf("after clear: %zu %s\n", v.size(), v[0]);
    char buf[8] = "xyz";
    std::vector<const char *> w;
    fill(&w, buf); fill(&w, "lit");
    printf("params: %zu %zu %s %s\n", count_x(buf, "xa"), w.size(), w[0], w[1]);
    std::vector<const char *> m = std::move(w);
    printf("moved: %zu %s\n", m.size(), m[0]);
    std::vector<const char *> t = with_lit(buf);
    printf("tied: %zu %s %s\n", t.size(), t[0], t[1]);
    t = with_lit("other");
    printf("tied again: %s\n", t[0]);
    const char *p = argc > 5 ? "lit" : buf;
    printf("cond: %s\n", p);
    std::unordered_set<const char *, text_hash, text_eq> u;
    u.insert(buf); u.insert("lit"); u.insert("xyz");
    char probe[8] = "lit";
    printf("uset: %zu %d %d\n", u.size(), (int)u.contains(probe), (int)u.contains("none"));
    return 0;
}
