// a net of declarations -- every builtin type, pointers, references, records, enumerations, pointers to functions and to members, arrays, namespaces, template-ids, repeats and their substitutions, noexcept function types (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
struct S { int a; }; union U { int a; float b; }; enum E { E0 }; enum class EC : short { A }; class C { public: int x; };
typedef S TS; using AS = S; typedef int (*FP)(int); typedef void (*VFP)(); typedef int S::*MP; typedef int (S::*MFP)(int);
namespace n1 { struct T { int v; }; namespace n2 { struct D { int w; }; enum NE { N0 }; } }
template<class A, class B> struct P2 { A a; B b; };
template<class A> struct V1 { A a; };
int f01(bool, char, signed char, unsigned char, short, unsigned short, int, unsigned, long, unsigned long, long long, unsigned long long);
int f02(float, double, long double, wchar_t, char16_t, char32_t, char8_t = u8'a');
int f03(__int128, unsigned __int128, decltype(nullptr), void *, const void *, volatile void *, const volatile void *);
int f04(int *, const int *, int *const, int **, const int *const *, int &, const int &, int &&, int *&);
int f05(S, S *, const S &, S &&, TS, AS, U, U *, E, EC, C, C &);
int f06(FP, VFP, int (*)(S, S *), int (&)(int), void (*)(void (*)(int)), int (*(*)(int))(double));
int f07(MP, MFP, int C::*, int (C::*)() const, void (S::*)(S &) volatile);
int f08(int[3], int[], int (*)[4], int (&)[5], const char (&)[6], int [2][3]);
int f09(n1::T, n1::n2::D, n1::T *, n1::n2::D &, n1::n2::NE, const n1::T &, n1::T, n1::n2::D);
int f10(P2<int, long>, P2<S, n1::T> *, V1<V1<int>>, P2<V1<int>, V1<int>> &, V1<int *>, V1<const char *>, V1<int (*)(int)>);
int f11(S, S, S *, S *, const S *, const S *, S **, S &, const S &);
int f12(int, ...);
int f13(const char *, const char *, char *, char **, const char **, char *const *);
int f14(_Complex double, _Complex float, __float128);
int f15(int (*)(int, ...), int (*)(), void (*)(const S &, S &&));
int f16(const int, volatile int, const volatile int *, int *restrict, int *const volatile);
namespace n1 { int g1(T, n2::D); int g2(n2::D *, n2::D *, T &); namespace n2 { int h1(D, T, NE); int h2(P2<D, T> &, V1<NE>); } }
namespace n1 { int g3(int (*)(T), T (*)(int), T (n2::D::*)); }
int f17(void) noexcept; int f18(int) noexcept(false);
int f19(void (*)() noexcept, void (*)() noexcept, void (S::*)() noexcept);
extern "C" int c1(int); extern "C" { int c2(S *); }
namespace std { typedef decltype(nullptr) nullptr_t; }
int f20(std::nullptr_t = nullptr);
int main() {
  S s{}; U u{}; C c{}; n1::T t{}; n1::n2::D d{}; int i = 0; const char *cc = ""; char *cp = nullptr; char **cpp = nullptr; const char **ccp = nullptr; int a3[3]; int a23[2][3]; int a4[4]; int a5[5];
  P2<int, long> p; P2<S, n1::T> ps; V1<V1<int>> vv; P2<V1<int>, V1<int>> pv; V1<int *> vp; V1<const char *> vc; V1<int (*)(int)> vf; P2<n1::n2::D, n1::T> pd; V1<n1::n2::NE> vn; S *sp = &s; S **spp = &sp; int *ip = &i; int **ipp = &ip; const int *cip = &i; const int *const *cipp = &cip;
  return f01(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) + f02(0, 0, 0, 0, 0, 0) + f03(0, 0, nullptr, nullptr, nullptr, nullptr, nullptr) + f04(ip, ip, ip, ipp, cipp, i, i, 1, ip) + f05(s, &s, s, S{}, s, s, u, &u, E0, EC::A, c, c)
    + f06(nullptr, nullptr, nullptr, c1, nullptr, nullptr) + f07(nullptr, nullptr, nullptr, nullptr, nullptr) + f08(a3, a3, &a4, a5, "12345", a23) + f09(t, d, &t, d, n1::n2::N0, t, t, d)
    + f10(p, &ps, vv, pv, vp, vc, vf) + f11(s, s, &s, &s, &s, &s, spp, s, s) + f12(1, 2) + f13(cc, cc, cp, cpp, ccp, cpp) + f14(0, 0, 0) + f15(nullptr, nullptr, nullptr) + f16(0, 0, nullptr, nullptr, nullptr)
    + n1::g1(t, d) + n1::g2(&d, &d, t) + n1::n2::h1(d, t, n1::n2::N0) + n1::n2::h2(pd, vn) + n1::g3(nullptr, nullptr, nullptr) + f17() + f18(1) + f19(nullptr, nullptr, nullptr) + c1(1) + c2(&s) + f20();
}
