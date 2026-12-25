// ... a struct's implicit move, of parts that do not throw
#include <cstdio>
#include <string>
#include <utility>
struct R { std::string v; int k; };
struct N { R r; N(std::string a) : r{std::move(a), 1} {} };
static void pop(own N *t, R &out) { R x = std::move(t->r); out = std::move(x); delete t; }
int main() { R o{"", 0}; pop(new N("abc"), o); std::printf("%s %d\n", o.v.c_str(), o.k); return 0; }
