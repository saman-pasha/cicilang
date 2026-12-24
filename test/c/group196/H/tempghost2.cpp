// the same over a class of the program's, each object counted
#include <cstdio>
#include <cstring>
#include <cstdlib>
static int made, gone;
struct S { char b[8]; S(const char *s) { std::strcpy(b, s); made++; } S(const S &o) { std::strcpy(b, o.b); made++; } ~S() { gone++; } const char *c() const { return b; } int n() const { return (int)std::strlen(b); } };
static S join(const S &a, const char *t) { S r(a); std::strcat(r.b, t); return r; }
static int len(const S &s) { int n = (int)std::strlen(join(s, "x").c()); return n; }
static int two(const S &s) { return std::abs(std::atoi(join(s, "1").c()) - std::abs(S("12").n())); }
static int sel(const S &s, bool f) { return f ? (int)std::strlen(join(s, "x").c()) : std::abs(S("q").n()); }
int main() {
  { S a("ab"); std::printf("%d %d %d %d\n", len(a), two(S("7")), sel(a, true), sel(a, false)); if (std::strlen(S("abc").c()) == 3 && std::strcmp(S("k").c(), "k") == 0) std::puts("yes"); }
  std::printf("%s\n", made == gone ? "even" : "uneven"); return 0;
}
