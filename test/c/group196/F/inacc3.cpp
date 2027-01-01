struct C { private: C(int); C(const C &); C(C &&); public: C(); };
struct G { C c;
  G(const G &o) : c(o.c) {}
};
struct G2 { C c;
  G2(G2 &&o) : c(static_cast<C &&>(o.c)) {}
};
struct H : C {
  H(const H &o) : C(o) {}
};
struct Q { Q(); protected: Q(const Q &); ~Q(); };
struct S { Q q; S(const S &) {} };
struct U { U(); private: ~U(); };
struct V : U { V() {} };
struct W { U u; W(int) {} };
struct X { ~X() = delete; };
struct Y { X x; ~Y() {} };
struct Y2 : X { ~Y2() {} };
struct M1 { private: M1 &operator=(const M1 &); };
struct M2 { M1 m; int k; };
void f(M2 &a, M2 &b) { a = b; }
struct M3 { M1 m; M3 &operator=(const M3 &o) { m = o.m; return *this; } };
struct I1 { private: I1(int); };
struct I2 : I1 { I2() : I1(4) {} };
class Pr { Pr(); int x; };
struct Ho { Pr p; };
Ho *mk() { return new Ho; }
Ho *mk2() { return new Ho(); }
struct Ar { Pr p[2]; };
void ar() { Ar a; }
struct In { Pr p; int k = 3; };
In in;
Ho ho[3];
