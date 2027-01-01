struct Tr { int id; Tr(int i = 0); Tr(const Tr &o); ~Tr(); }; Tr &&mv(Tr &);
struct H2 { Tr t[1]; int k; H2(Tr x) : t{mv(x)}, k(x.id) {} };
