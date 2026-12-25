#include <utility>
#include <cstdio>
struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; } ~Tr() { } };
struct H { Tr t; int k; H(Tr x) : t(std::move(x)), k(x.id) {} }; struct B : Tr { int k; B(Tr x) : Tr(std::move(x)), k(x.id) {} }; struct H2 { Tr t[1]; int k; H2(Tr x) : t{std::move(x)}, k(x.id) {} };
struct E1 { B b; int k; }; struct Two : Tr, H { int k; Two(Tr a, Tr b) : Tr(std::move(a)), H(std::move(b)), k(a.id) {} };
int main() { H h(Tr(3)); B b(Tr(4)); H2 h2(Tr(5)); printf("%d %d %d %d %d %d\n", h.t.id, h.k, b.id, b.k, h2.t[0].id, h2.k); E1 e{B(Tr(6)), 1}; E1 f{std::move(b), 2}; Two t(Tr(1), Tr(2)); printf("%d %d %d %d %d %d\n", e.b.id, f.b.id, b.id, t.Tr::id, t.t.id, t.k); }
