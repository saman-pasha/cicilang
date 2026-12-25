// a destructor's parts whose own destructor is deleted or not reached (1.6.214)
struct B { ~B() = delete; }; struct C { private: ~C(); };
struct D { B b; ~D() {} };
struct E : B { ~E(); }; E::~E() {}
struct F { C c; ~F() {} };
struct G : C { ~G() {} };
struct H { B b[2]; ~H(); }; H::~H() { int i; (void) i; }
struct J { B &r; ~J() {} };
