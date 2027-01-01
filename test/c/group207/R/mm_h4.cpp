extern "C" int printf(const char *, ...);
struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } Tr(Tr &&o) : id(o.id + 1000) { } ~Tr() { printf("~%d ", id); } }; Tr &&mv(Tr &t) { return static_cast<Tr &&>(t); }
struct H2 { Tr t[1]; int k; H2(Tr x) : t{mv(x)}, k(x.id) {} H2(Tr &x, int) : t{x}, k(1) {} H2(char) : t{Tr(4)}, k(2) {} H2(long) : t{static_cast<Tr &&>(*new Tr(9))}, k(2) {} };
int main() { H2 a(Tr(3)); Tr q(7); H2 b(q, 1), c('a'), d(1L); printf("%d %d %d %d\n", a.t[0].id, b.t[0].id, c.t[0].id, d.t[0].id); return 0; }
