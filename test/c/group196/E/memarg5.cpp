// a pointer to member argument's Itanium symbols (1.6.196), each instance called by clang++'s name of it
extern "C" int printf(const char *, ...);
struct S { int m; int k; int g() { return k; } int h() const { return m; } };
template<int S::*M> int m(S s) { return s.*M; } template<int (S::*F)()> int cf(S &s) { return (s.*F)(); } template<int (S::*F)() const> int cc(const S *s) { return (s->*F)(); } template<auto M> int au(S &s) { return s.*M; } template<class C, class T, T C::*M> T gen(C &c) { return c.*M; } template<int S::*M> int nul() { return M == nullptr; }
template int m<&S::m>(S); template int cf<&S::g>(S &); template int cc<&S::h>(const S *); template int au<&S::k>(S &); template int gen<S, int, &S::k>(S &); template int nul<nullptr>();
int a1(S) asm("_Z1mIXadL_ZN1S1mEEEEiS0_"); int a2(S &) asm("_Z2cfIXadL_ZN1S1gEvEEEiRS0_"); int a3(const S *) asm("_Z2ccIXadL_ZNK1S1hEvEEEiPKS0_"); int a4(S &) asm("_Z2auITnDaXadL_ZN1S1kEEEEiRS0_"); int a5(S &) asm("_Z3genI1SiTnMT_T0_XadL_ZNS0_1kEEEES2_RS1_"); int a6() asm("_Z3nulILM1Si0EEiv");
int main() { S s{7, 9}; printf("%d %d %d %d %d %d\n", a1(s), a2(s), a3(&s), a4(s), a5(s), a6()); }
