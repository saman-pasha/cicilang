#include <type_traits>
extern "C" int printf(const char *, ...);
template<class T1> struct Lazy1 { T1 f1; operator decltype(f1())() const {return f1();} };
int g1(){return 42;}
int go1(){ Lazy1<int(*)()> z1{g1}; int k1=z1; return k1; }
template<class T2> struct Lazy2 { T2 f2; operator decltype(f2 + 1)() const {return f2 + 1;} };
int go2(){ Lazy2<int> z2{4}; int k2=z2; return k2; }
struct Lazy3 { int (*f3)(); operator decltype(f3())() const {return f3();} };
int g3(){return 42;}
int go3(){ Lazy3 z3{g3}; int k3=z3; return k3; }
template<class T4> struct Lazy4 { T4 f4; auto get4() const -> decltype(f4()) { return f4(); } decltype(f4()) h4() { return f4(); } };
int g4(){return 42;}
int go4(){ Lazy4<int(*)()> z4{g4}; int k4=z4.get4(); return k4 + z4.h4(); }
template<class R5, class... A5> R5 callf5(R5(*f5)(A5...), std::type_identity_t<A5>... a5){ return f5(a5...); }
double half5(double x5, int n5){ return x5/n5; }
int go5(){ return (int)(callf5(half5,3,2) * 10); }
template <class T6> struct id6 { using type6 = T6; };
template<class R6, class... A6> R6 callf6(R6(*f6)(A6...), typename id6<A6>::type6... a6){ return f6(a6...); }
double half6(double x6, int n6){ return x6/n6; } int z6() { return 4; }
int go6(){ return (int)(callf6(half6,3,2) * 10) + callf6(z6); }
template <class T7> struct id7 { using type7 = T7; }; template <class T7> using id_t7 = typename id7<T7>::type7;
template<class... A7> int f7(void (*)(A7...), id_t7<A7>... a7){ return sizeof...(a7) + (0 + ... + (int)a7); } void h7(int, char) { }
template <class... A7> struct S7 { template <class... B7> int g7(id_t7<A7>... a7, B7... b7) { return sizeof...(a7) * 10 + sizeof...(b7); } };
int go7(){ return f7(h7, 3.5, 4) + S7<int, char>().g7(1, 2, 3); }
template<class T8> struct Q8 { constexpr operator double() const requires std::is_same_v<T8,int> { return 1; } };
int go8(){ return std::is_convertible_v<Q8<int>,double> * 2 + std::is_convertible_v<Q8<char>,double>; }
template <class T9> concept I9 = sizeof(T9) == 4; void f9(double); int g9(double) { return 1; } int g9(...) { return 2; }
template<class T9> struct Q9 { constexpr operator double() const requires I9<T9> { return 1; } constexpr operator bool() const requires (!I9<T9>) { return true; } };
template <class T9> struct Z9 { constexpr operator double() const requires I9<T9> { return 1; } };
template <class T9> concept C9 = requires(T9 t9) { f9(t9); };
int go9(){ Q9<int> a9; Q9<char> b9; double x9 = a9; bool y9 = b9; Z9<char> z9; return x9 * 10 + y9 + g9(Z9<int>()) * 100 - 100 + g9(z9) + C9<Z9<int>> * 4 + C9<Z9<char>> * 8; }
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
}
