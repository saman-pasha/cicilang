struct S { int s; };
struct B { B(int, int) {} B(S s) {} };
struct D : B {
  using B::B;
  D(const char *) : B(1, 2) {}
};
struct E : B { using B::B; };
struct H { H() = default; H(int) {} };
struct F : H { using H::H; };
void f(S *p) { D d(1.5f, 2, 3); D e(p); D g; E h(p); F j; F k(p); D l(1, 2); E m(S{}); }
