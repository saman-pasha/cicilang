struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } Tr(Tr &&o) : id(o.id + 1000) { } ~Tr(); }; struct H2 { Tr t[1]; int k; H2(char) : t{Tr(4)}, k(2) {} };
