#include <concepts>
#include <string>
extern "C" int printf(const char *, ...);
template <int N1> struct Sum1 { static const int v1 = N1 + Sum1<N1-1>::v1; }; template <> struct Sum1<0> { static const int v1 = 0; };
int go1() { return Sum1<100>::v1 % 200; }
template <int N2> struct Sum2 { static const int v2 = N2 + Sum2<N2-1>::v2; }; template <> struct Sum2<0> { static const int v2 = 0; };
int go2() { return Sum2<300>::v2 % 200; }
template <int N3> struct Sum3 { static const int v3 = N3 + Sum3<N3-1>::v3; }; template <> struct Sum3<0> { static const int v3 = 0; };
int go3() { return Sum3<900>::v3 % 200; }
template <int N4> int f4() { if constexpr (N4 == 0) return 0; else return 1 + f4<N4-1>(); }
int go4() { return f4<300>() % 200; }
template <int N5> constexpr int f5() { if constexpr (N5 == 0) return 0; else return 1 + f5<N5-1>(); }
int go5() { constexpr int k5 = f5<300>(); return k5 % 200; }
template <int N6> struct L6 : L6<N6 - 1> { int m6; }; template <> struct L6<0> { int m6; };
int go6() { return sizeof(L6<200>) % 201; }
template<class T7> concept Ct7 = requires(T7 c7){ { c7+c7 } -> std::integral; };
template<class T7> concept Cu7 = requires(T7 c7){ { +c7 } -> std::signed_integral; };
template<class T7> concept Cv7 = requires(T7 c7){ { c7.f7() } -> std::copyable; };
struct A7 { int f7(){return 1;} };
int go7(){ return Ct7<int> + Cu7<int> * 2 + Cv7<A7> * 4 + Ct7<double> * 8; }
template <class T8> concept I8 = sizeof(T8) == 4; namespace n8 { template <class T8> concept J8 = sizeof(T8) == 4; template <class T8, class U8> concept K8 = sizeof(T8) == sizeof(U8); }
template<class T8> concept Ct8 = requires(T8 c8){ { c8+c8 } -> I8; }; template<class T8> concept Cn8 = requires(T8 c8){ { c8+c8 } -> n8::J8; }; template<class T8> concept Ck8 = requires(T8 c8){ { c8+c8 } -> n8::K8<float>; };
int go8(){ return Ct8<int> + Cn8<int> * 2 + Ck8<int> * 4 + Cn8<double> * 8; }
struct pair9 { int k9; }; int go9(){ pair9 p9{1}; return p9.k9; }
int less10(int a10, int b10) { return a10 - b10; } int plus10(int a10) { return a10 + 1; } int allocator10 = 3; int go10(){ return less10(3, 1) + plus10(1) + allocator10; }
int swap11(int a11) { return a11 * 2; } int move11(int k11) { return k11; } int get(int k11) { return k11; } int go11(){ return swap11(2) + move11(1) + get(1); }
int size(int k12) { return k12; } int hash12(int k12) { return k12 + 1; } int next12(int k12) { return k12; } int go12(){ return size(1) + hash12(1) + next12(1); }
int count13(int k13) { return k13; } int find(int k13) { return k13; } int end(int k13) { return k13; } int data(int k13) { return k13; } int go13(){ return count13(1) + find(1) + end(1) + data(1); }
int hash14(int k14) { return k14 + 1; } int go14() { return hash14(1); }
int hash15(const char *k15) { return k15[1]; } int go15() { return hash15("ab"); }
int hash16(double k16) { return k16; } int tuple16(const char *) { return 1; } int optional16(const char *) { return 2; } int pair16(int, const char *) { return 3; } int go16() { return hash16(1) + tuple16("a") + optional16("a") + pair16(1, "a"); }
struct Acc17 { int t17{}; void go17(){ auto a17=[this]()->Acc17&{ return *this; }; a17().t17++; } };
int go17(){ Acc17 k17; k17.go17(); return k17.t17; }
struct Acc18 { int t18{}; int go18(){ auto a18=[this]()->Acc18*{ return this; }; auto b18=[this]{ return this; }; auto c18=[this]() -> const Acc18 & { return *this; }; auto d18=[*this]() mutable -> Acc18 & { return *this; }; auto e18=[this](int k18) -> Acc18 & { t18 += k18; return *this; }; auto f18 = [&]() -> Acc18 { return *this; }; a18()->t18++; b18()->t18++; d18().t18 = 50; e18(2).t18++; e18(1).go2_18(); return c18().t18 + d18().t18 + f18().t18; } void go2_18() { t18++; } };
int go18(){ Acc18 k18; int r18 = k18.go18(); return r18 * 2 + k18.t18; }
struct Acc19 { int t19 = 1; Acc19 &self19() { return *this; } int go19() { auto a19 = [this](auto x19) -> Acc19 & { t19 += x19; return *this; }; return a19(1).self19().t19 + a19(2).t19; } };
int go19(){ Acc19 k19; return k19.go19(); }
struct A20; int n20 = 0;
template<class... T20> struct Vi20; template<class T20> struct Vi20<T20>{ void visit20(const T20&){ n20 += 1; } };
struct Shape20 { void acc20(Vi20<A20>& v20) const; };
struct A20:Shape20{};
void Shape20::acc20(Vi20<A20>& v20) const { v20.visit20(static_cast<const A20&>(*this)); }
int go20(){ A20 x20; Vi20<A20> a20; x20.acc20(a20); return n20; }
struct A21; int n21 = 0;
template<class T21> struct Vi21; template<class T21> struct Vi21<T21 *>{ void visit21(const T21&){ n21 += 1; } };
struct Shape21 { void acc21(Vi21<A21 *>& v21) const; };
struct A21:Shape21{};
void Shape21::acc21(Vi21<A21 *>& v21) const { v21.visit21(static_cast<const A21&>(*this)); }
int go21(){ A21 x21; Vi21<A21 *> a21; x21.acc21(a21); return n21; }
struct A22; int n22 = 0; struct B22;
template<class... T22> struct Vi22; template<class T22, class... U22> struct Vi22<T22, U22...> : Vi22<U22...> { using Vi22<U22...>::visit22; void visit22(const T22&){ n22 += 1; } }; template<class T22> struct Vi22<T22>{ void visit22(const T22&){ n22 += 10; } };
struct Shape22 { virtual void acc22(Vi22<A22, B22>& v22) const = 0; };
struct A22:Shape22{ void acc22(Vi22<A22, B22>& v22) const override; };
struct B22:Shape22{ void acc22(Vi22<A22, B22>& v22) const override; };
void A22::acc22(Vi22<A22, B22>& v22) const { v22.visit22(*this); }
void B22::acc22(Vi22<A22, B22>& v22) const { v22.visit22(*this); }
int go22(){ A22 x22; B22 y22; Vi22<A22, B22> a22; x22.acc22(a22); y22.acc22(a22); return n22; }
struct A3_23 { int d23; constexpr int g23() const {return d23;} };
template<A3_23 A23> struct H23 { template<int I23> static constexpr auto at23=A23.g23()+I23; static constexpr int k23 = A23.g23(); static constexpr auto j23 = A23.d23 * 2; template <int I23> static constexpr int bt23 = A23.d23 + I23; };
int go23(){ return H23<A3_23{3}>::at23<1> + H23<A3_23{3}>::k23 * 10 + H23<A3_23{2}>::j23 + H23<A3_23{2}>::bt23<4>; }
template <int N24> struct H24 { template<int I24> static constexpr auto at24=N24+I24; template <class T24> static constexpr auto z24 = sizeof(T24) + N24; };
int go24(){ return H24<3>::at24<1> + H24<3>::z24<int>; }
struct A3_25 { int d25; constexpr int g25() const {return d25;} };
template<A3_25 A25> struct H25 { template<int I25> static constexpr auto at25=A25.g25()+I25; };
int go25(){ return H25<A3_25{3}>::at25<1>; }
struct A3_26 { int d26; constexpr int g26() const {return d26;} };
template<A3_26 A26> struct H26 { template<int I26> static constexpr int at26=A26.g26()+I26; };
int go26(){ return H26<A3_26{3}>::at26<1>; }
struct A3_27 { int d27; constexpr int g27() const {return d27;} };
template<A3_27 A27> constexpr int at27=A27.g27();
int go27(){ return at27<A3_27{3}>; }
struct A3_28 { int d28; constexpr int g28() const {return d28;} };
template<A3_28 A28, int I28> constexpr auto at28=A28.g28() + I28; template<A3_28 A28> constexpr auto bt28=A28.d28;
int go28(){ return at28<A3_28{3}, 4> + bt28<A3_28{4}>; }
struct A3_29 { int d29; constexpr int g29() const {return d29;} }; constexpr A3_29 q29{5};
template<int I29> constexpr auto at29=q29.g29() + I29;
int go29(){ return at29<4>; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
  printf(" = %d\n", go15());
  printf(" = %d\n", go16());
  printf(" = %d\n", go17());
  printf(" = %d\n", go18());
  printf(" = %d\n", go19());
  printf(" = %d\n", go20());
  printf(" = %d\n", go21());
  printf(" = %d\n", go22());
  printf(" = %d\n", go23());
  printf(" = %d\n", go24());
  printf(" = %d\n", go25());
  printf(" = %d\n", go26());
  printf(" = %d\n", go27());
  printf(" = %d\n", go28());
  printf(" = %d\n", go29());
}
