// an owner live across a library function whose noexcept is a condition that holds (1.6.214; [except.spec])
#include <cstdio>
#include <string>
#include <vector>
#include <utility>
struct N { std::string v; std::vector<int> w; N(std::string a) : v(std::move(a)), w(3, 1) {} };
static bool pop(own N *t, std::string &out, std::vector<int> &w) { out = std::move(t->v); w = std::move(t->w); std::swap(out, t->v); out.swap(t->v); delete t; return true; }
int main() { std::string o; std::vector<int> w; pop(new N("abc"), o, w); std::printf("%s %zu\n", o.c_str(), w.size()); return 0; }
