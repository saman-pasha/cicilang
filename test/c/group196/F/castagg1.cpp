struct A { int j; void m(); }; struct S; struct D : A { ~D() = delete; int j; D(const D &); }; struct NC { NC(); NC(const NC &) = delete; }; struct AB { virtual void v() = 0; }; class PD { ~PD(); public: PD(); }; class PC { PC(const PC &); public: PC(); }; struct MO { MO(); MO(MO &&); }; struct X2 { X2(int); }; typedef A AT; enum class E { q };
void f0(int *ip) { static_cast<A>(ip); }
void f1(int *ip) { (A) ip; }
void f2(int *ip) { A(4); }
void f3(int *ip) { (void) (AT) ip; (void) AT(ip); }
void f4(int *ip) { (void) static_cast<X2>(ip); (void) (X2) ip; (void) X2(ip); }
void f5(int *ip, E e) { A a = static_cast<A>(e); A b = (A) 1.5; }
