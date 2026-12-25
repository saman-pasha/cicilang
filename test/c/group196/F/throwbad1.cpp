struct A { int j; void m(); }; struct S; struct D : A { ~D() = delete; int j; D(const D &); }; struct NC { NC(); NC(const NC &) = delete; }; struct AB { virtual void v() = 0; }; class PD { ~PD(); public: PD(); }; class PC { PC(const PC &); public: PC(); }; struct MO { MO(); MO(MO &&); }; struct X2 { X2(int); }; typedef A AT; enum class E { q };
void f0(D &d) { throw d; }
void f1(NC &d) { throw d; }
void f2(AB &d) { throw d; }
void f3(PD &d) { throw d; }
void f4(PC &d) { throw d; }
void f5(S *s) { throw *s; }
void f6(S *s) { throw s; }
