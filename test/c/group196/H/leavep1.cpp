// what a member function leaves in its object's own fields
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; own char *c; int k;
  void clear() { std::free(a); a = nullptr; std::free(c); c = nullptr; }
  int len() { return a ? (int)std::strlen(a) : 0; }
  void fill(const char *t) noexcept { std::free(a); a = strdup(t); } };
static void show(S &s) { std::printf("%s %s %d\n", s.a ? s.a : "-", s.c ? s.c : "-", s.len()); }
int main() {
  S s = {}; defer(s) { s.clear(); }
  s.fill("abc"); const char *p = s.a; std::printf("%d %s\n", s.len(), p); show(s); std::puts(p);
  s.clear(); s.a = strdup("again"); show(s); return 0;
}
