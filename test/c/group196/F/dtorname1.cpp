struct A { int j; void m(); }; struct S; struct D : A { ~D() = delete; int j; D(const D &); }; struct NC { NC(); NC(const NC &) = delete; }; struct AB { virtual void v() = 0; }; class PD { ~PD(); public: PD(); }; class PC { PC(const PC &); public: PC(); }; struct MO { MO(); MO(MO &&); }; struct X2 { X2(int); }; typedef A AT; enum class E { q };
void f(A a, D &d, AT *p, int i, E e) { a.~D(); d.~A(); p->~AT(); a.~AT(); p->~D(); typedef int I; i.~I(); typedef long L; i.~L(); e.~E(); }
template <class T> void g(T *p) { p->~T(); } template <class T> struct V { void m(T *t) { t->~T(); } ~V(); }; void f(A *a, int *i, V<int> *v) { g(a); g(i); g(v); v->~V<int>(); v->~V(); v->m(i); a->A::~A(); }
void n(A *a) { a->~nope(); }
