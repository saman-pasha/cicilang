// WHAT noexcept SAYS OF A NEW-EXPRESSION, A dynamic_cast TO A REFERENCE, A typeid, A DESTRUCTOR, A delete, A MEMBER FUNCTION NAMED BARE AND A NESTED CLASS (1.6.214;
// [expr.unary.noexcept]/3, clang's canThrow): each was true, with no word, in a body, a specification and a constant
#include <new>
#include <typeinfo>
extern "C" int printf(const char *, ...);
struct B { virtual ~B() {} static int bs() { return 1; } static int bq() noexcept { return 1; } int bm() { return 1; } int bmq() noexcept { return 1; } struct BN { BN() {} }; };
struct Td { ~Td() noexcept(false) {} }; struct Nn { Nn() noexcept {} Nn(int) {} }; struct On { On() noexcept {} void *operator new(decltype(sizeof(0)) n) noexcept { return ::operator new(n); } void operator delete(void *p) { ::operator delete(p); } };
struct Oo { Oo() {} void *operator new(decltype(sizeof(0)) n) noexcept { return ::operator new(n); } void operator delete(void *p) { ::operator delete(p); } };
struct A : B {
  struct N { N() {} N(int) noexcept {} }; struct Q { Q() noexcept {} }; struct R { int v; }; typedef N TN; using TQ = Q; char buf[64]; B *b = nullptr; Td *t = nullptr; int *p = nullptr;
  static int f() { return 1; } static int g() noexcept { return 1; } int h() { return 1; } int i() noexcept { return 1; } static int o(int) { return 1; } static int o(long) noexcept { return 1; } int c(N) noexcept { return 1; }
  int news() { bool a[] = { noexcept(new int), noexcept(new int(3)), noexcept(new int[3]), noexcept(new int{3}), noexcept(::new int), noexcept(new (buf) int), noexcept(new (buf) int[2]), noexcept(new (std::nothrow) int), noexcept(new (buf) Nn), noexcept(new (buf) Nn(3)), noexcept(new On), noexcept(new Oo), noexcept(new Nn), noexcept(1 + *new int) }; int r = 0; for (bool x : a) r = r * 2 + x; return r; }
  int casts() { bool a[] = { noexcept(dynamic_cast<A &>(*b)), noexcept(dynamic_cast<A *>(b)), noexcept(typeid(*b)), noexcept(typeid(A)), noexcept(typeid(*p)), noexcept(Td()), noexcept(delete t), noexcept(delete p), noexcept(delete[] t), noexcept(Nn()), noexcept(sizeof(new int)) }; int r = 0; for (bool x : a) r = r * 2 + x; return r; }
  int calls() { bool a[] = { noexcept(f()), noexcept(g()), noexcept(h()), noexcept(i()), noexcept(bs()), noexcept(bq()), noexcept(bm()), noexcept(bmq()), noexcept(o(1)), noexcept(o(1L)), noexcept(A::f()), noexcept(A::g()), noexcept(c(N())), noexcept(c(N(1))), noexcept(g() + f()), noexcept(true ? g() : f()) }; int r = 0; for (bool x : a) r = r * 2 + x; return r; }
  int nested() { bool a[] = { noexcept(N()), noexcept(N(1)), noexcept(Q()), noexcept(R()), noexcept(TN()), noexcept(TQ()), noexcept(A::N()), noexcept(A::Q()), noexcept(BN()), noexcept(B::BN()), noexcept(R{ 1 }) }; int r = 0; for (bool x : a) r = r * 2 + x; return r; }
  void s1() noexcept(noexcept(N())) {} void s2() noexcept(noexcept(Q())) {} void s3() noexcept(noexcept(f())) {} void s4() noexcept(noexcept(g())) {} void s5() noexcept(noexcept(new int)) {} void s6() noexcept(noexcept(o(1L))) {}
  int (*fp)() = nullptr; int (*fq)() noexcept = nullptr; R r{}, *pr = nullptr; struct U { int g() { return 1; } int gq() noexcept { return 1; } } u, *pu = nullptr;
  int thru() { bool a[] = { noexcept(this->h()), noexcept(this->i()), noexcept((*this).h()), noexcept((*this).i()), noexcept(fp()), noexcept(fq()), noexcept((*fp)()), noexcept((*fq)()), noexcept(this->fp()), noexcept(this->fq()), noexcept(u.g()), noexcept(u.gq()), noexcept(pu->g()), noexcept(pu->gq()), noexcept(this->u.g()), noexcept(this->f()) }; int r = 0; for (bool x : a) r = r * 2 + x; return r; }
  int thrul() { auto l = [&] { return noexcept(this->h()) * 32 + noexcept(this->i()) * 16 + noexcept(fp()) * 8 + noexcept(fq()) * 4 + noexcept(u.g()) * 2 + noexcept(pu->gq()); }; return l(); }
  int lam() { auto l = [&] { return noexcept(f()) * 8 + noexcept(g()) * 4 + noexcept(h()) * 2 + noexcept(i()); }; return l(); }
};
template <class T> struct Tm { struct N { N() {} N(int) noexcept {} }; static int f() { return 1; } static int g() noexcept { return 1; } int m() { return noexcept(N()) * 8 + noexcept(N(1)) * 4 + noexcept(f()) * 2 + noexcept(g()); } };
int main() {
  A a; printf("%x %x %x %x %x %d %d\n", a.news(), a.casts(), a.calls(), a.nested(), a.thru(), a.lam(), a.thrul());
  printf("%d%d%d%d%d%d %d\n", noexcept(a.s1()), noexcept(a.s2()), noexcept(a.s3()), noexcept(a.s4()), noexcept(a.s5()), noexcept(a.s6()), Tm<int>().m()); return 0;
}
