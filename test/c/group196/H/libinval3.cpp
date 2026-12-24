// what a library object's elements keep: valid programs, each form on its own line
#include <cstdio>
#include <vector>
#include <list>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
struct Node { int v; std::unique_ptr<Node> next; };
static int spliced() { std::list<int> a{1, 2}, b; auto it = a.begin(); b.splice(b.end(), a, it); a.clear(); return *it + b.front(); }
static int strs() { std::string s = "ab"; const char *c = s.c_str(); int n = c[0]; s += "cd"; c = s.c_str(); n += c[3]; std::string_view v = s; n += v.size(); s.clear(); v = "lit"; return n + v[0]; }
static int roomy() { std::string s; s.reserve(64); s = "a"; const char *c = s.data(); for (int i = 0; i < 20; i++) s += 'b'; return c[5]; }
static int opt() { std::optional<int> o = 3; int &r = *o; o = 4; int a = r; o.reset(); o = 5; return a + *o; }
static int linked() { auto h = std::make_unique<Node>(); h->v = 1; Node *t = h.get(); for (int i = 2; i < 5; i++) { t->next = std::make_unique<Node>(); t = t->next.get(); t->v = i; } int s = 0; for (Node *n = h.get(); n; n = n->next.get()) s += n->v; h = std::move(h->next); return s + h->v; }
static void grow(std::vector<int> &v) { int *p = &v[0]; v.push_back(3); (void)v; int *q = &v[0]; std::printf("%d\n", q[0]); p = q; std::printf("%d\n", *p); }
int main() { std::vector<int> v{5}; std::printf("%d\n", spliced()); std::printf("%d\n", strs()); std::printf("%d\n", roomy()); std::printf("%d\n", opt()); std::printf("%d\n", linked()); v.reserve(100); grow(v); return 0; }
