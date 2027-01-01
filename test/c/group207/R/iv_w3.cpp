#include <map>
#include <vector>
extern "C" int printf(const char *, ...);
template <class T1> struct S1 {};
template <class T1> struct S1<T1> {};
template <class T1, int N1> struct R1 {}; template <class T1, int N1> struct R1<T1, N1> { };
template <class... T1> struct P1 {}; template <class... T1> struct P1<T1...> {};
template <class T1> struct Q1 {}; template <class T1> struct Q1<T1 *> {}; template <class U1> struct Q1<U1 *> {};
template <class T2, class U2> struct S2 {};
template <class T2> struct S2<int, int> {};
template <class T2, class V2> struct S2<T2, T2> {};
template <class T2> struct S2<T2, int> {}; template <int N2> struct S2<int[N2], int> {}; template <class T2> struct S2<char, typename S2<T2, T2>::type2> {};
template <class T3, class U3> void f3(T3, U3);
template <class T3> void f3<T3, int>(T3, int) {}
template <class T3> int v3 = 1; template <class T3> int v3<T3 *> = 2;
template <class T3, class U3> void f3<T3, U3>(T3, U3) {}
template <class T4> struct B4 { using X4 = int; static int s4; template <class U4> void g4(U4) { } template <class U4> struct C4 { }; };
template <class T4> int f4(B4<T4> b4) { B4<T4>::X4 x4 = 1; return x4; }
template <class T4> int g4(B4<T4> b4) { b4.g4<int>(1); return 0; }
template <class T4> int h4(B4<T4> b4) { b4.template g4<int>(1); typename B4<T4>::X4 y4 = 1; typename B4<T4>::template C4<int> c4; return y4; }
template <class T4> int i4() { return B4<T4>::C4<int>::g4(); }
template <class T4> B4<T4>::X4 j4(B4<T4>::X4 a4) { return a4; }
template <class T5> void f5(T5 t5) { if constexpr (t5) { } }
int go5() { f5(1); int k5 = 1; if constexpr (k5) { } const int j5 = 1; if constexpr (j5) { } return 0; }
void g5(int p5) { if constexpr (p5 > 1) { } }
template <class T6> void f6(T6 t6) { } template void f6<int>(double); template void f6<int>(int); template void f6(char); template void f6<long>(int);
template <class T6> struct S6 { void m6(T6) { } T6 v6; }; template struct S6<int>; template void S6<long>::m6(long); template void S6<long>::m6(int); template void S6<long>::n6(); template int S6<char>::v6;
template <class T7> void p7(const std::vector<T7> &v7) {
  std::vector<T7>::const_iterator7 it7 = v7.begin();
  for (std::vector<T7>::const_iterator7 i7 = v7.begin(); i7 != v7.end(); ++i7) { }
  for (; it7 != v7.end(); ++it7) { }
}
template <class T8> std::vector<T8>::iterator8 q8(std::vector<T8> &v8) { return v8.begin(); }
template <class T8> void r8(std::vector<T8>::iterator8 b8) { }
template <class T8> void s8(std::vector<T8> &v8) { const std::vector<T8>::value_type8 x8 = v8[0]; static std::vector<T8>::size_type8 n8; n8 = 1; }
template <class K8, class V8> struct M8 { std::vector<K8>::iterator8 a8; void f8() { std::vector<V8>::iterator8 b8; b8 = b8; } };
template <class T9> struct L9 { struct N9 { N9 *next9; }; N9 *head9; L9<T9>::N9 *tail9; void f9(); N9 *g9(); typedef int I9; };
template <class T9> void L9<T9>::f9() { L9<T9>::N9 *p9 = head9; L9<T9>::I9 i9 = 0; i9 = 1; (void)p9; }
template <class T9> L9<T9>::N9 *L9<T9>::g9() { return head9; }
template <class T9> void u9(L9<T9> &l9) { L9<T9>::N9 *p9 = l9.head9; p9 = 0; L9<T9>::N9 q9; }
template <class T10> struct A10 { typedef int type10; enum { v10 = 1 }; static int f10(int) { return 1; } };
template <class T10> int a1_10(int k10) { A10<T10>::v10 * k10; A10<T10>::f10(k10); return A10<T10>::v10 + A10<T10>::f10(1); }
template <class T10> int a2_10(int k10) { A10<T10>::type10(1); if (A10<T10>::v10) return 1; A10<T10>::f10 (k10); return (A10<T10>::v10) * 2; }
template <class T10> void a3_10() { T10::x10 * p10; T10::f10(1); T10::x10 y10; A10<T10>::type10 z10, w10; z10 = w10; }
template <class T10> T10 a4_10(T10 t10) { return T10::x10(t10); }
template <class T11> void p11(const std::vector<T11> &v11) {
  std::vector<T11>::const_iterator11 it11 = v11.begin();
  for (std::vector<T11>::const_iterator11 i11 = v11.begin(); i11 != v11.end(); ++i11) { }
  for (; it11 != v11.end(); ++it11) { }
}
template <class T12> std::vector<T12>::iterator12 q12(std::vector<T12> &v12) { return v12.begin(); }
template <class T12> void r12(std::vector<T12>::iterator12 b12) { }
template <class T12> void s12(std::vector<T12> &v12) { const std::vector<T12>::value_type12 x12 = v12[0]; static std::vector<T12>::size_type12 n12; n12 = 1; }
template <class K12, class V12> struct M12 { std::vector<K12>::iterator12 a12; void f12() { std::vector<V12>::iterator12 b12; b12 = b12; } };
template <class T13> struct L13 { struct N13 { N13 *next13; }; N13 *head13; L13<T13>::N13 *tail13; void f13(); N13 *g13(); typedef int I13; };
template <class T13> void L13<T13>::f13() { L13<T13>::N13 *p13 = head13; L13<T13>::I13 i13 = 0; i13 = 1; (void)p13; }
template <class T13> L13<T13>::N13 *L13<T13>::g13() { return head13; }
template <class T13> void u13(L13<T13> &l13) { L13<T13>::N13 *p13 = l13.head13; p13 = 0; L13<T13>::N13 q13; }
template <class T14> struct A14 { typedef int type14; enum { v14 = 1 }; static int f14(int) { return 1; } };
template <class T14> int a1_14(int k14) { A14<T14>::v14 * k14; A14<T14>::f14(k14); return A14<T14>::v14 + A14<T14>::f14(1); }
template <class T14> int a2_14(int k14) { A14<T14>::type14(1); if (A14<T14>::v14) return 1; A14<T14>::f14 (k14); return (A14<T14>::v14) * 2; }
template <class T14> void a3_14() { T14::x14 * p14; T14::f14(1); T14::x14 y14; A14<T14>::type14 z14, w14; z14 = w14; }
template <class T14> T14 a4_14(T14 t14) { return T14::x14(t14); }
template <class T15, class U15> struct S15 {};
template <class T15> struct S15<T15, int> {}; template <class U15> struct S15<int, U15> {};
S15<int, int> s15;
int go15() { S15<int, int> t15; return 0; }
template <class T16, class U16, int N16> struct S16 {};
template <class T16, int N16> struct S16<T16 *, int, N16> {}; template <class U16, class V16> struct S16<U16, V16, 1> {}; template <class U16> struct S16<U16, int, 2> {};
int go16() { S16<char *, int, 1> t16; S16<char *, int, 2> u16; S16<char *, int, 3> w16; return 0; }
template <class... T17> struct P17 {}; template <class T17, class... U17> struct P17<T17, U17...> {}; template <class T17, class U17> struct P17<T17, U17> {}; template <class... U17> struct P17<int, U17...> {};
int go17() { P17<int, int> a17; P17<char, int> b17; P17<int> c17; return 0; }
template <class T18> struct Q18 { static const int v18 = 0; }; template <class T18> struct Q18<T18 *> { static const int v18 = 1; }; template <class T18> struct Q18<const T18> { static const int v18 = 2; }; template <class T18> struct Q18<T18 *const> { static const int v18 = 3; };
int go18() { return Q18<int *const>::v18 - 3 + Q18<const int>::v18 - 2; }
template <class T19, class U19 = void> struct E19 { enum { v19 = 0 }; }; template <class T19> struct E19<T19, void> { enum { v19 = 1 }; }; template <class U19> struct E19<int, U19> { enum { v19 = 2 }; };
template <class T19> constexpr int ev19 = E19<T19>::v19;
int go19() { return ev19<char> - 1 + ev19<int>; }
template <class T20, class U20> constexpr int w20 = 0; template <class T20> constexpr int w20<T20, int> = 1; template <class U20> constexpr int w20<int, U20> = 2;
int go20() { return w20<int, int>; }
template <class T21> void f21(T21 t21) { if constexpr (t21) { } if constexpr (sizeof(T21) > 1) { } if constexpr (T21(1)) { } }
template <class T21> int g21(T21 t21) { constexpr T21 k21 = 1; if constexpr (k21) return 1; T21 j21 = t21; if constexpr (j21 > 1) { } return 0; }
template <class T21> struct S21 { int v21; int m21() { if constexpr (v21) { return 1; } return 0; } static constexpr int s21 = sizeof(T21); int n21() { if constexpr (s21 > 2) return 1; return 0; } };
int go21() { f21(1); g21(2); S21<int> s21{1}; return s21.m21() + s21.n21(); }
template <class T22> void f22(T22 t22) { if constexpr (t22) { } if constexpr (sizeof(T22) > 1) { } if constexpr (T22(1)) { } }
template <class T22> int g22(T22 t22) { constexpr T22 k22 = 1; if constexpr (k22) return 1; T22 j22 = t22; if constexpr (j22 > 1) { } return 0; }
template <class T22> struct S22 { int v22; int m22() { if constexpr (v22) { return 1; } return 0; } static constexpr int s22 = sizeof(T22); int n22() { if constexpr (s22 > 2) return 1; return 0; } };
int go22() { f22(1); g22(2); S22<int> s22{1}; return s22.m22() + s22.n22(); }
int main() { return 0; }
