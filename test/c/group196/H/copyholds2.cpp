// a move constructor and an assignment that swap a plain pointer member, a copy by a member function
#include <cstdio>
#include <utility>
struct Ref { const char *s; int n; Ref() : s(nullptr), n(0) {} Ref(const char *q, int k) : s(q), n(k) {} Ref(Ref &&o) : s(std::exchange(o.s, nullptr)), n(o.n) {} Ref &operator=(Ref &&o) { std::swap(s, o.s); std::swap(n, o.n); return *this; } void take(const Ref &o) { s = o.s; n = o.n; } };
int main() { char b[4] = "abc"; Ref a(b, 3), c(std::move(a)); Ref d; d = std::move(c); Ref e; e.take(d); std::printf("%s %d %d\n", e.s, e.n, a.s == nullptr); return 0; }
