#include <utility>
struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; } ~Tr() { } };
struct Pr { Tr a; int k; };
int g() { Tr c(1); Pr p{std::move(c), 2}; return p.a.id - 1; }
int g2() { Tr c(1); Pr p = {std::move(c), 2}; Pr q{std::move(p)}; Pr *r = new Pr{std::move(q.a), 3}; delete r; return p.a.id - 1; }
int g3() { Tr c(1); Tr d[2] = {std::move(c), 2}; return d[0].id; }
#include <cstdio>
int main() { printf("%d %d %d\n", g(), g2(), g3()); Tr c(7); auto l = [x = std::move(c)] { return x.id; }; auto m = [y = std::move(l)] { return y() + 1; }; printf("%d %d %d\n", c.id, l(), m()); Tr a(1), b(2); Pr z[2] = {{std::move(a), 1}, {std::move(b), 2}}; printf("%d %d %d\n", a.id, b.id, z[1].a.id); static Pr s{std::move(z[0].a), 4}; const Pr &r = Pr{std::move(z[1].a), 5}; printf("%d %d %d\n", z[0].a.id, r.a.id, s.a.id); }
