#include <cstdio>
#include <utility>
struct Tr { static int live; int id; Tr(int i = 0) : id(i) { live++; } Tr(const Tr &o) : id(o.id + 100) { live++; } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; live++; } Tr &operator=(const Tr &o) { id = o.id + 1000; return *this; } Tr &operator=(Tr &&o) noexcept { id = o.id; o.id = -2; return *this; } ~Tr() { live--; } };
int Tr::live = 0;
struct Pair { Tr a, b; }; struct Hold { Tr t[2]; int k = 3; };
Tr f(int i) { Tr t(i); return t; } Tr g(Tr t) { return t; } Tr h(bool c) { Tr a(1), b(2); return c ? a : b; } Tr &&mv(Tr &t) { return std::move(t); } const Tr &cr(const Tr &t) { return t; }
Pair mk() { Pair p{Tr(5), 6}; return p; }
int main() {
    { Tr a = f(3); Tr b = g(a); Tr c = g(std::move(a)); Tr d = h(true); Tr e = mv(b); Tr e2 = cr(c); printf("%d %d %d %d %d %d %d\n", a.id, b.id, c.id, d.id, e.id, e2.id, Tr::live); }
    { Pair p = mk(); Pair q = p; Pair r = std::move(p); q = r; r = mk(); printf("%d %d %d %d %d %d %d\n", p.a.id, p.b.id, q.a.id, q.b.id, r.a.id, r.b.id, Tr::live); }
    { Hold h1{}; h1.t[0].id = 4; Hold h2 = h1; Hold h3 = std::move(h1); h2 = std::move(h3); printf("%d %d %d %d %d %d\n", h1.t[0].id, h2.t[0].id, h3.t[1].id, h2.k, h1.t[1].id, Tr::live); }
    { const Tr &r = f(8); Tr &&s = f(9); s.id++; const Tr &t = Pair{Tr(1), Tr(2)}.b; printf("%d %d %d %d\n", r.id, s.id, t.id, Tr::live); }
    { Tr a(1); Tr b(2); std::swap(a, b); Tr c = (a, b); Tr d = (true ? std::move(a) : std::move(b)); (void)(Tr(7), 1); Tr e{std::move(c)}; auto l = [x = std::move(d)]() mutable { return std::move(x); }; Tr m = l(); printf("%d %d %d %d %d %d %d\n", a.id, b.id, c.id, d.id, e.id, m.id, Tr::live); }
    { Tr *p = new Tr[3]{1, 2}; printf("%d %d %d %d ", p[0].id, p[1].id, p[2].id, Tr::live); delete[] p; int i = 0; for (Tr t(5); t.id < 8; t.id++, i += Tr::live) { Tr u(t); if (u.id == 106) continue; } printf("%d %d\n", i, Tr::live); }
    try { Tr a(1); throw Tr(4); } catch (Tr &e) { printf("%d %d\n", e.id, Tr::live); } printf("%d\n", Tr::live);
}
