extern "C" int printf(const char *, ...);
template<class K1> struct Map1 { struct Pair1 { K1 a1; }; int lt1(const typename Map1<K1>::Pair1&a1) const { return a1.a1; } };
int go1(){ Map1<int> m1; return m1.lt1({1}); }
template<class K2> struct Map2 { struct Pair2 { K2 a2; }; int lt2(const typename Map2::Pair2&a2) const { return a2.a2; } };
int go2(){ Map2<int> m2; return m2.lt2({1}); }
template<class K3> struct Map3 { typedef K3 Pair3; int lt3(const typename Map3::Pair3&a3) const { return a3; } };
int go3(){ Map3<int> m3; return m3.lt3(1); }
struct Map4 { struct Pair4 { int a4; }; int lt4(const Map4::Pair4&a4) const { return a4.a4; } };
int go4(){ Map4 m4; return m4.lt4({1}); }
template<class K5> struct Map5 { struct Pair5 { K5 a5; }; int lt5(typename Map5::Pair5 a5) const { return a5.a5; } typename Map5::Pair5 mk5() { return {3}; } };
int go5(){ Map5<int> m5; return m5.lt5({1}) + m5.mk5().a5; }
template<class K6> struct Map6 { typedef K6 Pair6; int lt6(const typename Map6<K6>::Pair6&a6) const { return a6; } };
int go6(){ Map6<int> m6; return m6.lt6(1); }
template<class K7> struct Map7 { typedef K7 Pair7; int lt7(const typename Map7<K7>::Pair7&a7) { return a7; } };
int go7(){ Map7<int> m7; return m7.lt7(1); }
template<class K8> struct Map8 { typedef K8 Pair8; int lt8(typename Map8<K8>::Pair8 a8) { return a8; } };
int go8(){ Map8<int> m8; return m8.lt8(1); }
template<class K9> struct Map9 { typedef K9 Pair9; typename Map9<K9>::Pair9 lt9(int a9) { return a9; } };
int go9(){ Map9<int> m9; return m9.lt9(1); }
template<class K10> struct Mup10 { typedef K10 type10; int lt10(typename Mup10<K10>::type10 a10) { return a10; } };
int go10(){ Mup10<int> m10; return m10.lt10(1); }
template<class K11> struct Mup11 { typedef K11 type11; int lt11(typename Mup11<K11>::type11 a11); }; template <class K11> int Mup11<K11>::lt11(typename Mup11<K11>::type11 a11) { return a11; }
int go11(){ Mup11<int> m11; return m11.lt11(1); }
template <class K12, class V12 = int, int N12 = 4> struct Map12 { struct Node12 { K12 k12; V12 v12; Node12 *next12; typedef Node12 *Ptr12; }; typedef Node12 *It12; using value_type12 = V12; enum Color12 { red12, blue12 }; It12 find12(const K12 &k12) const; typename Map12<K12, V12, N12>::It12 begin() const { return h12; } typename Map12<K12, V12, N12>::Node12::Ptr12 top12() { return h12; } typename Map12::value_type12 sum12(typename Map12<K12, V12, N12>::It12 a12, typename Map12::Color12 c12) { V12 s12 = 0; for (; a12; a12 = a12->next12) s12 += a12->v12; return s12 + c12; } void add12(K12 k12, V12 v12) { p12[c12] = Node12{k12, v12, h12}; h12 = &p12[c12]; c12++; } typename Map12<K12, V12, N12>::Node12 *h12 = nullptr; Node12 p12[4]; int c12 = 0; typename Map12<K12, V12, 7>::value_type12 z12 = 1; };
template <class K12, class V12, int N12> typename Map12<K12, V12, N12>::It12 Map12<K12, V12, N12>::find12(const K12 &k12) const { for (It12 p12 = h12; p12; p12 = p12->next12) if (p12->k12 == k12) return p12; return nullptr; }
int go12() { Map12<int> m12; m12.add12(1, 5); m12.add12(2, 6); return m12.sum12(m12.begin(), Map12<int>::blue12) * 10 + m12.find12(1)->v12 + m12.top12()->v12 + m12.z12; }
template <class T13> struct Vec13 { typedef T13 value_type13; typedef T13 *iterator13; typedef const T13 *const_iterator13; typedef unsigned long size_type13; T13 d13[4]{}; size_type13 n13 = 0; typename Vec13<T13>::iterator13 begin() { return d13; } typename Vec13<T13>::const_iterator13 end() const { return d13 + n13; } typename Vec13<T13>::size_type13 size13() const { return n13; } Vec13 &push13(const typename Vec13<T13>::value_type13 &x13) { d13[n13++] = x13; return *this; } friend bool operator==(const Vec13<T13> &a13, typename Vec13<T13>::size_type13 k13) { return a13.n13 == k13; } operator typename Vec13<T13>::size_type13() const { return n13; } Vec13(typename Vec13<T13>::size_type13 k13 = 0) : n13(k13) {} };
int go13() { Vec13<int> v13; v13.push13(3).push13(4); int s13 = 0; for (Vec13<int>::iterator13 i13 = v13.begin(); i13 != v13.end(); ++i13) s13 += *i13; return s13 * 10 + (int)v13.size13() + (v13 == 2ul); }
template <class T14> struct Tr14 { typedef typename T14::value_type14 value_type14; typedef value_type14 *pointer14; }; template <class T14> struct Box14 { typedef T14 value_type14; typedef typename Tr14<Box14<T14>>::pointer14 pointer14; T14 v14; pointer14 p14() { return &v14; } typename Tr14<Box14>::value_type14 get14() const { return v14; } };
int go14() { Box14<int> b14{4}; *b14.p14() = 7; return b14.get14(); }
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
}
