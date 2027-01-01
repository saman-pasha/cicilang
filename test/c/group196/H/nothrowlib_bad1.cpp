// ... a copy's assignment may throw
#include <cstdio>
#include <string>
#include <utility>
struct N { std::string v; N(std::string a) : v(std::move(a)) {} };
static bool pop(own N *t, std::string &out) { out = t->v; delete t; return true; }
int main() { std::string o; pop(new N("abc"), o); std::printf("%s\n", o.c_str()); return 0; }
