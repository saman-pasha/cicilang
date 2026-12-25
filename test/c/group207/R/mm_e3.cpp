struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } ~Tr() { } };
struct H2 { Tr t[1]; int k; H2(Tr x) : t{static_cast<Tr &&>(x)}, k(x.id) {} };
struct H3 { int t[1]; int k; H3(int x) : t{(x)}, k(x) {} };
int g(int); struct H4 { int t[1]; int k; H4(int x) : t{g(x)}, k(x) {} };
