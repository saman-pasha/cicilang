#include <utility>
#include <cstdio>
struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; } Tr &operator=(const Tr &o) { id = o.id + 1000; return *this; } Tr &operator=(Tr &&o) { id = o.id + 2000; o.id = -2; return *this; } ~Tr() { } };
struct Hd { Tr t; Hd(Tr &&a, Tr &&b, bool c) : t(c ? std::move(a) : std::move(b)) {} }; struct Ag { Tr t; int k; };
int take(Tr &&t) { return t.id; } int val(Tr t) { return t.id; } Tr pick(Tr a, Tr b, bool c) { return c ? std::move(a) : std::move(b); }
int main(int argc, char **) {
    bool b = argc == 1; Tr c(1), d(2); Tr e = b ? std::move(c) : Tr(3); Tr f = b ? d : std::move(d); printf("%d %d %d %d\n", c.id, d.id, e.id, f.id);
    Tr g(4), h(5); Tr i(!b ? std::move(g) : std::move(h)); Tr j{b ? std::move(g) : b ? std::move(h) : std::move(i)}; printf("%d %d %d %d\n", g.id, h.id, i.id, j.id);
    Hd k(Tr(6), Tr(7), !b); Ag l{b ? std::move(e) : std::move(f), 1}; printf("%d %d %d %d\n", k.t.id, l.t.id, e.id, f.id); printf("%d %d\n", take(b ? std::move(l.t) : std::move(f)), val(b ? std::move(l.t) : std::move(f))); printf("%d %d\n", l.t.id, pick(Tr(8), Tr(9), !b).id);
    Tr m(10), n(11), o; o = b ? std::move(m) : std::move(n); printf("%d %d %d\n", m.id, n.id, o.id); Tr p = (argc++, std::move(n)); Tr *q = new Tr(b ? std::move(p) : std::move(o)); auto r = [s = b ? std::move(o) : std::move(p)] { return s.id; }; printf("%d %d %d %d %d\n", n.id, p.id, q->id, o.id, r()); delete q;
    Tr u[2] = {b ? std::move(k.t) : Tr(1), b ? Tr(12) : std::move(k.t)}; printf("%d %d %d\n", k.t.id, u[0].id, u[1].id);
}
