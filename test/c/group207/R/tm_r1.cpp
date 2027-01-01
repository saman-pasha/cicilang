#include <type_traits>
extern "C" int printf(const char *, ...);
struct Curr1 { template<int N1> std::enable_if_t<(N1>0),int> pos1(){ return N1; } template<int N1> std::enable_if_t<(N1<=0),int> pos1(){ return -1; } };
int go1(){ return Curr1{}.pos1<4>() * 10 + Curr1{}.pos1<-4>(); }
struct A2 { template <class T2> int f2(T2) { return 1; } template <class T2> long f2(T2, int = 0) { return 2; } template <class T2> typename T2::q2 g2(T2) { return 3; } template <class T2> int g2(T2) { return 4; } };
int go2() { A2 a2; return a2.f2(1, 2) + a2.g2(1) * 10; }
template<class U3> char f3(U3&); template<class U3> long f3(...);
template<class U3> char g3(U3(*)[3]); template<class U3> long g3(...);
template<class U3> char h3(typename U3::t3*); template<class U3> long h3(...);
template<class U3> char k3(U3*,int U3::*); template<class U3> long k3(...); template <class U3> char m3(U3 *); template <class U3> long m3(...); struct A3 { };
int go3(){ return (int)sizeof(g3<void>(0)) + (int)sizeof(h3<int>(0)) * 2 + (int)sizeof(g3<int()>(0)) * 3 + (int)sizeof(k3<int>(0,0)) * 4 + sizeof(g3<int>(0)) * 5 + sizeof(k3<A3>(0, 0)) * 6 + sizeof(m3<int &>(0)) * 7 + sizeof(g3<int &>(0)); }
template<class...> using V4=void;
template<class T4, class=void> struct AR4{ static constexpr int v4=0; }; template<class T4> struct AR4<T4,V4<T4&>>{ static constexpr int v4=1; }; template<class T4, class=void> struct AP4 { static constexpr int v4=0; }; template<class T4> struct AP4<T4,V4<T4 *>>{ static constexpr int v4=1; };
template <class T4, class = V4<T4 &&>> int q4(int) { return 1; } template <class T4> int q4(...) { return 2; }
int go4(){ return AR4<int>::v4 + AR4<void>::v4 * 2 + AR4<const void>::v4 * 4 + AP4<int &>::v4 * 8 + AP4<void>::v4 * 16 + q4<void>(0) * 32 + q4<int>(0) * 100; }
template <class U5> char m5(U5 *); template <class U5> long m5(...); int go5(){ return sizeof(m5<int &>(0)); }
template<class U6> char g6(U6(*)[3]); template<class U6> long g6(...); int go6(){ return sizeof(g6<int &>(0)); }
template<class U7> char g7(U7(*)[3]); template<class U7> long g7(...); int go7(){ return sizeof(g7<int ()>(0)); }
struct A8 { }; template<class U8> char k8(U8*,int U8::*); template<class U8> long k8(...); int go8(){ return sizeof(k8<int>(0,0)) + sizeof(k8<A8>(0, 0)) * 6; }
template<class U9> char g9(U9(*)[3]); template<class U9> long g9(...); int go9(){ return sizeof(g9<void>(0)); }
template<class T10> extern int tid10; template<class T10> int tid10=7;
int go10(){ return tid10<int>; }
template<class T11> extern const int cid11; template<class T11> const int cid11 = sizeof(T11); template <class T11> extern T11 q11; template <> int q11<int> = 5; template <class T11> T11 q11 = T11(2);
int go11(){ return cid11<int> * 10 + q11<int> + q11<long>; }
struct S12 { template <class T12> static int m12; }; template <class T12> int S12::m12 = 6; template <class T12> struct R12 { static T12 v12; template <class U12> static U12 w12; }; template <class T12> T12 R12<T12>::v12 = 3; template <class T12> template <class U12> U12 R12<T12>::w12 = 4;
int go12() { S12::m12<int>++; return S12::m12<int> * 10 + S12::m12<char> + R12<int>::v12 + R12<int>::w12<char>; }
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
}
