#include <utility>
struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } ~Tr() { } };
struct H2 { Tr t[1]; int k; H2(Tr x) : t{std::move(x)}, k(x.id) {} };
