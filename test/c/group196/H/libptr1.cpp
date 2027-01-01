// pointers that a library's calls answer: into the object that the chain starts at, by a table too, and the library's own
#include <array>
#include <cstdio>
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
#include <system_error>
#include <vector>
struct P { int a, b; };
static P gp{7, 8};
static P &ref() { return gp; }
int main() {
    std::vector<P> v{{1, 2}, {3, 4}}; int *b = &v[0].b, *c = &v.back().a; std::printf("%d %d\n", *b, *c);
    std::array<P, 2> a{{{5, 6}, {7, 8}}}; int *h = &a[1].b; std::printf("%d\n", *h);
    std::map<int, std::string> n{{1, "ab"}}; const char *s = n.find(1)->second.c_str(); std::string *t = &n.find(1)->second; std::printf("%s %zu\n", s, t->size());
    std::vector<std::string> w{"xy"}; const char *d = w.front().data(); std::printf("%s\n", d);
    try { throw std::runtime_error("abc"); } catch (const std::exception &e) { const char *m = e.what(); std::printf("%s\n", m); }
    std::error_code e; const char *cn = e.category().name(); std::printf("%s\n", cn);
    std::streambuf *sb = std::cout.rdbuf(); int *g = &ref().b; std::printf("%d %d\n", sb != nullptr, *g); return 0;
}
