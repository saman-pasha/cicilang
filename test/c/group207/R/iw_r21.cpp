extern "C" int printf(const char *, ...);
template <class T1> struct rr1 { typedef T1 t1; }; template <class T1> struct rr1<T1 &> { typedef T1 t1; }; template <class T1> constexpr typename rr1<T1>::t1 &&mv1(T1 &&x1) { return static_cast<typename rr1<T1>::t1 &&>(x1); }
struct M1 { int k1; M1() : k1(0) { } M1(int x1) : k1(x1) { } M1(const M1 &o1) : k1(o1.k1) { printf("cc "); } M1(M1 &&o1) : k1(o1.k1) { o1.k1 = -1; printf("mc "); } M1 &operator=(const M1 &o1) { k1 = o1.k1; printf("ca "); return *this; } M1 &operator=(M1 &&o1) { k1 = o1.k1; o1.k1 = -2; printf("ma "); return *this; } };
struct N1 { int k1 = 1; N1() = default; N1(const N1 &o1) : k1(o1.k1) { printf("ncc "); } N1 &operator=(const N1 &o1) { k1 = o1.k1; printf("nca "); return *this; } };
struct Z1 { Z1() = default; Z1(Z1 &&) { printf("zmc "); } Z1 &operator=(Z1 &&) { printf("zma "); return *this; } Z1(const Z1 &) = default; Z1 &operator=(const Z1 &) = default; };
struct C0_1 { Z1 a0_1[2]; N1 m1_1; int i2_1 = 4; C0_1() = default; C0_1(const C0_1 &) = default; C0_1(C0_1 &&) = default; C0_1 &operator=(C0_1 &&) = default; };
struct C1_1 { M1 m0_1; C1_1() = default; C1_1(const C1_1 &) = default; C1_1 &operator=(const C1_1 &) = default; C1_1 &operator=(C1_1 &&) = default; };
struct C2_1 : C0_1, N1 { int i0_1; C2_1() = default; };
struct C3_1 : Z1 { C3_1() = default; C3_1 &operator=(const C3_1 &) = default; C3_1 &operator=(C3_1 &&) = default; };
struct C4_1 : public C3_1 { C4_1() = default; C4_1(C4_1 &&) = default; C4_1 &operator=(const C4_1 &) = default; C4_1 &operator=(C4_1 &&) = default; ~C4_1() = default; };
struct C5_1 : M1 { C5_1() = default; C5_1(C5_1 &&) = default; };
template <class T1> T1 give1(T1 x1) { return x1; }
template <class T1> T1 mk1() { T1 x1; return x1; }
template <class T1> struct Box1 { T1 t1; int z1 = 3; };
template <class T1> void run1(const char *n1) {
  constexpr bool cc1 = __is_constructible(T1, const T1 &), mc1 = __is_constructible(T1, T1 &&), ca1 = __is_assignable(T1 &, const T1 &), ma1 = __is_assignable(T1 &, T1 &&);
  printf("%s %d%d%d%d\n", n1, cc1, mc1, ca1, ma1); T1 x1, y1;
  if constexpr (cc1) { T1 a1 = x1; printf("| "); T1 b1(x1); printf("| "); T1 c1{x1}; printf("| "); Box1<T1> q1{x1}; Box1<T1> r1 = q1; printf("| "); T1 ar1[2] = {x1, x1}; (void)ar1; printf("\n"); }
  if constexpr (mc1) { T1 a1 = mv1(x1); printf("| "); T1 b1 = mk1<T1>(); printf("| "); T1 c1 = give1(mk1<T1>()); printf("| "); T1 d1 = give1(mv1(a1)); printf("| "); Box1<T1> q1{mk1<T1>()}; Box1<T1> r1 = mv1(q1); printf("| "); auto l1 = [t1 = mv1(d1)]() mutable { return mv1(t1); }; T1 e1 = l1(); printf("\n"); }
  if constexpr (ca1) { x1 = y1; printf("| "); Box1<T1> q1, r1; q1 = r1; printf("| "); T1 ar1[2], as1[2]; for (int i1 = 0; i1 < 2; i1++) ar1[i1] = as1[i1]; printf("\n"); }
  if constexpr (ma1) { x1 = mv1(y1); printf("| "); x1 = T1(); printf("| "); Box1<T1> q1, r1; q1 = mv1(r1); printf("| "); if constexpr (mc1) x1 = mk1<T1>(); printf("\n"); }
}
int go1() { run1<M1>("M"); run1<N1>("N"); run1<Z1>("Z"); run1<C0_1>("C0"); run1<C1_1>("C1"); run1<C2_1>("C2"); run1<C3_1>("C3"); run1<C4_1>("C4"); run1<C5_1>("C5"); return 0; }
template <class T2> struct rr2 { typedef T2 t2; }; template <class T2> struct rr2<T2 &> { typedef T2 t2; }; template <class T2> constexpr typename rr2<T2>::t2 &&mv2(T2 &&x2) { return static_cast<typename rr2<T2>::t2 &&>(x2); }
struct M2 { int k2; M2() : k2(0) { } M2(int x2) : k2(x2) { } M2(const M2 &o2) : k2(o2.k2) { printf("cc "); } M2(M2 &&o2) : k2(o2.k2) { o2.k2 = -1; printf("mc "); } M2 &operator=(const M2 &o2) { k2 = o2.k2; printf("ca "); return *this; } M2 &operator=(M2 &&o2) { k2 = o2.k2; o2.k2 = -2; printf("ma "); return *this; } };
struct N2 { int k2 = 1; N2() = default; N2(const N2 &o2) : k2(o2.k2) { printf("ncc "); } N2 &operator=(const N2 &o2) { k2 = o2.k2; printf("nca "); return *this; } };
struct Z2 { Z2() = default; Z2(Z2 &&) { printf("zmc "); } Z2 &operator=(Z2 &&) { printf("zma "); return *this; } Z2(const Z2 &) = default; Z2 &operator=(const Z2 &) = default; };
struct C0_2 { M2 m0_2; C0_2() = default; C0_2(const C0_2 &) = default; C0_2 &operator=(const C0_2 &) = default; C0_2 &operator=(C0_2 &&) = default; };
struct C1_2 { int i0_2; C1_2() = default; C1_2(C1_2 &&) = default; C1_2 &operator=(const C1_2 &o2) { i0_2 = o2.i0_2; printf("C1ca "); return *this; } ~C1_2() { printf("~C1 "); } };
struct C2_2 { M2 m0_2; C2_2() = default; C2_2(C2_2 &&) = default; };
template <class T2> T2 give2(T2 x2) { return x2; }
template <class T2> T2 mk2() { T2 x2; return x2; }
template <class T2> struct Box2 { T2 t2; int z2 = 3; };
template <class T2> void run2(const char *n2) {
  constexpr bool cc2 = __is_constructible(T2, const T2 &), mc2 = __is_constructible(T2, T2 &&), ca2 = __is_assignable(T2 &, const T2 &), ma2 = __is_assignable(T2 &, T2 &&);
  printf("%s %d%d%d%d\n", n2, cc2, mc2, ca2, ma2); T2 x2, y2;
  if constexpr (cc2) { T2 a2 = x2; printf("| "); T2 b2(x2); printf("| "); T2 c2{x2}; printf("| "); Box2<T2> q2{x2}; Box2<T2> r2 = q2; printf("| "); T2 ar2[2] = {x2, x2}; (void)ar2; printf("\n"); }
  if constexpr (mc2) { T2 a2 = mv2(x2); printf("| "); T2 b2 = mk2<T2>(); printf("| "); T2 c2 = give2(mk2<T2>()); printf("| "); T2 d2 = give2(mv2(a2)); printf("| "); Box2<T2> q2{mk2<T2>()}; Box2<T2> r2 = mv2(q2); printf("| "); auto l2 = [t2 = mv2(d2)]() mutable { return mv2(t2); }; T2 e2 = l2(); printf("\n"); }
  if constexpr (ca2) { x2 = y2; printf("| "); Box2<T2> q2, r2; q2 = r2; printf("| "); T2 ar2[2], as2[2]; for (int i2 = 0; i2 < 2; i2++) ar2[i2] = as2[i2]; printf("\n"); }
  if constexpr (ma2) { x2 = mv2(y2); printf("| "); x2 = T2(); printf("| "); Box2<T2> q2, r2; q2 = mv2(r2); printf("| "); if constexpr (mc2) x2 = mk2<T2>(); printf("\n"); }
}
int go2() { run2<M2>("M"); run2<N2>("N"); run2<Z2>("Z"); run2<C0_2>("C0"); run2<C1_2>("C1"); run2<C2_2>("C2"); return 0; }
template <class T3> struct rr3 { typedef T3 t3; }; template <class T3> struct rr3<T3 &> { typedef T3 t3; }; template <class T3> constexpr typename rr3<T3>::t3 &&mv3(T3 &&x3) { return static_cast<typename rr3<T3>::t3 &&>(x3); }
struct M3 { int k3; M3() : k3(0) { } M3(int x3) : k3(x3) { } M3(const M3 &o3) : k3(o3.k3) { printf("cc "); } M3(M3 &&o3) : k3(o3.k3) { o3.k3 = -1; printf("mc "); } M3 &operator=(const M3 &o3) { k3 = o3.k3; printf("ca "); return *this; } M3 &operator=(M3 &&o3) { k3 = o3.k3; o3.k3 = -2; printf("ma "); return *this; } };
struct N3 { int k3 = 1; N3() = default; N3(const N3 &o3) : k3(o3.k3) { printf("ncc "); } N3 &operator=(const N3 &o3) { k3 = o3.k3; printf("nca "); return *this; } };
struct Z3 { Z3() = default; Z3(Z3 &&) { printf("zmc "); } Z3 &operator=(Z3 &&) { printf("zma "); return *this; } Z3(const Z3 &) = default; Z3 &operator=(const Z3 &) = default; };
struct C0_3 { int i0_3 = 5; Z3 m1_3; N3 m2_3; C0_3() = default; C0_3(const C0_3 &o3) : i0_3(o3.i0_3), m1_3(o3.m1_3), m2_3(o3.m2_3) { printf("C0cc "); } C0_3(C0_3 &&) = default; C0_3 &operator=(const C0_3 &) = default; };
struct C1_3 : M3, N3 { C1_3() = default; C1_3(const C1_3 &) = default; C1_3(C1_3 &&) = default; };
struct C2_3 : N3 { Z3 m0_3; int i1_3; M3 m2_3; C2_3() = default; C2_3 &operator=(const C2_3 &) = default; C2_3 &operator=(C2_3 &&o3) { N3::operator=(mv3(o3)); m0_3 = mv3(o3.m0_3); i1_3 = mv3(o3.i1_3); m2_3 = mv3(o3.m2_3); printf("C2ma "); return *this; } ~C2_3() = default; };
struct C3_3 : public Z3, C1_3 { C3_3() = default; C3_3(C3_3 &&) = default; C3_3 &operator=(C3_3 &&) = default; };
struct C4_3 { int i0_3; C4_3() = default; C4_3 &operator=(const C4_3 &o3) { i0_3 = o3.i0_3; printf("C4ca "); return *this; } ~C4_3() = default; };
struct C5_3 { C4_3 a0_3[2]; C5_3() = default; C5_3(const C5_3 &) = default; C5_3(C5_3 &&) = default; C5_3 &operator=(C5_3 &&) = default; };
template <class T3> T3 give3(T3 x3) { return x3; }
template <class T3> T3 mk3() { T3 x3; return x3; }
template <class T3> struct Box3 { T3 t3; int z3 = 3; };
template <class T3> void run3(const char *n3) {
  constexpr bool cc3 = __is_constructible(T3, const T3 &), mc3 = __is_constructible(T3, T3 &&), ca3 = __is_assignable(T3 &, const T3 &), ma3 = __is_assignable(T3 &, T3 &&);
  printf("%s %d%d%d%d\n", n3, cc3, mc3, ca3, ma3); T3 x3, y3;
  if constexpr (cc3) { T3 a3 = x3; printf("| "); T3 b3(x3); printf("| "); T3 c3{x3}; printf("| "); Box3<T3> q3{x3}; Box3<T3> r3 = q3; printf("| "); T3 ar3[2] = {x3, x3}; (void)ar3; printf("\n"); }
  if constexpr (mc3) { T3 a3 = mv3(x3); printf("| "); T3 b3 = mk3<T3>(); printf("| "); T3 c3 = give3(mk3<T3>()); printf("| "); T3 d3 = give3(mv3(a3)); printf("| "); Box3<T3> q3{mk3<T3>()}; Box3<T3> r3 = mv3(q3); printf("| "); auto l3 = [t3 = mv3(d3)]() mutable { return mv3(t3); }; T3 e3 = l3(); printf("\n"); }
  if constexpr (ca3) { x3 = y3; printf("| "); Box3<T3> q3, r3; q3 = r3; printf("| "); T3 ar3[2], as3[2]; for (int i3 = 0; i3 < 2; i3++) ar3[i3] = as3[i3]; printf("\n"); }
  if constexpr (ma3) { x3 = mv3(y3); printf("| "); x3 = T3(); printf("| "); Box3<T3> q3, r3; q3 = mv3(r3); printf("| "); if constexpr (mc3) x3 = mk3<T3>(); printf("\n"); }
}
int go3() { run3<M3>("M"); run3<N3>("N"); run3<Z3>("Z"); run3<C0_3>("C0"); run3<C1_3>("C1"); run3<C2_3>("C2"); run3<C3_3>("C3"); run3<C4_3>("C4"); run3<C5_3>("C5"); return 0; }
template <class T4> struct rr4 { typedef T4 t4; }; template <class T4> struct rr4<T4 &> { typedef T4 t4; }; template <class T4> constexpr typename rr4<T4>::t4 &&mv4(T4 &&x4) { return static_cast<typename rr4<T4>::t4 &&>(x4); }
struct M4 { int k4; M4() : k4(0) { } M4(int x4) : k4(x4) { } M4(const M4 &o4) : k4(o4.k4) { printf("cc "); } M4(M4 &&o4) : k4(o4.k4) { o4.k4 = -1; printf("mc "); } M4 &operator=(const M4 &o4) { k4 = o4.k4; printf("ca "); return *this; } M4 &operator=(M4 &&o4) { k4 = o4.k4; o4.k4 = -2; printf("ma "); return *this; } };
struct N4 { int k4 = 1; N4() = default; N4(const N4 &o4) : k4(o4.k4) { printf("ncc "); } N4 &operator=(const N4 &o4) { k4 = o4.k4; printf("nca "); return *this; } };
struct Z4 { Z4() = default; Z4(Z4 &&) { printf("zmc "); } Z4 &operator=(Z4 &&) { printf("zma "); return *this; } Z4(const Z4 &) = default; Z4 &operator=(const Z4 &) = default; };
struct C0_4 { Z4 m0_4; C0_4() = default; C0_4(const C0_4 &) = default; C0_4 &operator=(C0_4 &&) = default; };
struct C1_4 : public C0_4 { int i0_4 = 8; C1_4() = default; C1_4(const C1_4 &) = default; C1_4 &operator=(C1_4 &&) = default; ~C1_4() = default; };
struct C2_4 : C1_4 { C2_4() = default; C2_4(const C2_4 &o4) : C1_4(o4) { printf("C2cc "); } C2_4(C2_4 &&) = default; C2_4 &operator=(const C2_4 &) = default; C2_4 &operator=(C2_4 &&o4) { C1_4::operator=(mv4(o4)); printf("C2ma "); return *this; } };
template <class T4> T4 give4(T4 x4) { return x4; }
template <class T4> T4 mk4() { T4 x4; return x4; }
template <class T4> struct Box4 { T4 t4; int z4 = 3; };
template <class T4> void run4(const char *n4) {
  constexpr bool cc4 = __is_constructible(T4, const T4 &), mc4 = __is_constructible(T4, T4 &&), ca4 = __is_assignable(T4 &, const T4 &), ma4 = __is_assignable(T4 &, T4 &&);
  printf("%s %d%d%d%d\n", n4, cc4, mc4, ca4, ma4); T4 x4, y4;
  if constexpr (cc4) { T4 a4 = x4; printf("| "); T4 b4(x4); printf("| "); T4 c4{x4}; printf("| "); Box4<T4> q4{x4}; Box4<T4> r4 = q4; printf("| "); T4 ar4[2] = {x4, x4}; (void)ar4; printf("\n"); }
  if constexpr (mc4) { T4 a4 = mv4(x4); printf("| "); T4 b4 = mk4<T4>(); printf("| "); T4 c4 = give4(mk4<T4>()); printf("| "); T4 d4 = give4(mv4(a4)); printf("| "); Box4<T4> q4{mk4<T4>()}; Box4<T4> r4 = mv4(q4); printf("| "); auto l4 = [t4 = mv4(d4)]() mutable { return mv4(t4); }; T4 e4 = l4(); printf("\n"); }
  if constexpr (ca4) { x4 = y4; printf("| "); Box4<T4> q4, r4; q4 = r4; printf("| "); T4 ar4[2], as4[2]; for (int i4 = 0; i4 < 2; i4++) ar4[i4] = as4[i4]; printf("\n"); }
  if constexpr (ma4) { x4 = mv4(y4); printf("| "); x4 = T4(); printf("| "); Box4<T4> q4, r4; q4 = mv4(r4); printf("| "); if constexpr (mc4) x4 = mk4<T4>(); printf("\n"); }
}
int go4() { run4<M4>("M"); run4<N4>("N"); run4<Z4>("Z"); run4<C0_4>("C0"); run4<C1_4>("C1"); run4<C2_4>("C2"); return 0; }
template <class T5> struct rr5 { typedef T5 t5; }; template <class T5> struct rr5<T5 &> { typedef T5 t5; }; template <class T5> constexpr typename rr5<T5>::t5 &&mv5(T5 &&x5) { return static_cast<typename rr5<T5>::t5 &&>(x5); }
struct M5 { int k5; M5() : k5(0) { } M5(int x5) : k5(x5) { } M5(const M5 &o5) : k5(o5.k5) { printf("cc "); } M5(M5 &&o5) : k5(o5.k5) { o5.k5 = -1; printf("mc "); } M5 &operator=(const M5 &o5) { k5 = o5.k5; printf("ca "); return *this; } M5 &operator=(M5 &&o5) { k5 = o5.k5; o5.k5 = -2; printf("ma "); return *this; } };
struct N5 { int k5 = 1; N5() = default; N5(const N5 &o5) : k5(o5.k5) { printf("ncc "); } N5 &operator=(const N5 &o5) { k5 = o5.k5; printf("nca "); return *this; } };
struct Z5 { Z5() = default; Z5(Z5 &&) { printf("zmc "); } Z5 &operator=(Z5 &&) { printf("zma "); return *this; } Z5(const Z5 &) = default; Z5 &operator=(const Z5 &) = default; };
struct C0_5 : M5 { C0_5() = default; C0_5(const C0_5 &) = default; C0_5(C0_5 &&) = default; C0_5 &operator=(const C0_5 &) = default; };
struct C1_5 : Z5, public C0_5 { Z5 a0_5[2]; C1_5() = default; C1_5(C1_5 &&o5) : Z5(mv5(o5)), C0_5(mv5(o5)) { printf("C1mc "); } C1_5 &operator=(const C1_5 &o5) { Z5::operator=(o5); C0_5::operator=(o5); printf("C1ca "); return *this; } C1_5 &operator=(C1_5 &&o5) { Z5::operator=(mv5(o5)); C0_5::operator=(mv5(o5)); printf("C1ma "); return *this; } ~C1_5() { printf("~C1 "); } };
struct C2_5 : C0_5 { int i0_5 = 5; int i1_5 = 5; C2_5() = default; C2_5(const C2_5 &) = default; C2_5(C2_5 &&o5) : C0_5(mv5(o5)), i0_5(mv5(o5.i0_5)), i1_5(mv5(o5.i1_5)) { printf("C2mc "); } };
struct C3_5 { C3_5() = default; C3_5(const C3_5 &) = default; C3_5(C3_5 &&) = default; C3_5 &operator=(const C3_5 &o5) { printf("C3ca "); return *this; } };
template <class T5> T5 give5(T5 x5) { return x5; }
template <class T5> T5 mk5() { T5 x5; return x5; }
template <class T5> struct Box5 { T5 t5; int z5 = 3; };
template <class T5> void run5(const char *n5) {
  constexpr bool cc5 = __is_constructible(T5, const T5 &), mc5 = __is_constructible(T5, T5 &&), ca5 = __is_assignable(T5 &, const T5 &), ma5 = __is_assignable(T5 &, T5 &&);
  printf("%s %d%d%d%d\n", n5, cc5, mc5, ca5, ma5); T5 x5, y5;
  if constexpr (cc5) { T5 a5 = x5; printf("| "); T5 b5(x5); printf("| "); T5 c5{x5}; printf("| "); Box5<T5> q5{x5}; Box5<T5> r5 = q5; printf("| "); T5 ar5[2] = {x5, x5}; (void)ar5; printf("\n"); }
  if constexpr (mc5) { T5 a5 = mv5(x5); printf("| "); T5 b5 = mk5<T5>(); printf("| "); T5 c5 = give5(mk5<T5>()); printf("| "); T5 d5 = give5(mv5(a5)); printf("| "); Box5<T5> q5{mk5<T5>()}; Box5<T5> r5 = mv5(q5); printf("| "); auto l5 = [t5 = mv5(d5)]() mutable { return mv5(t5); }; T5 e5 = l5(); printf("\n"); }
  if constexpr (ca5) { x5 = y5; printf("| "); Box5<T5> q5, r5; q5 = r5; printf("| "); T5 ar5[2], as5[2]; for (int i5 = 0; i5 < 2; i5++) ar5[i5] = as5[i5]; printf("\n"); }
  if constexpr (ma5) { x5 = mv5(y5); printf("| "); x5 = T5(); printf("| "); Box5<T5> q5, r5; q5 = mv5(r5); printf("| "); if constexpr (mc5) x5 = mk5<T5>(); printf("\n"); }
}
int go5() { run5<M5>("M"); run5<N5>("N"); run5<Z5>("Z"); run5<C0_5>("C0"); run5<C1_5>("C1"); run5<C2_5>("C2"); run5<C3_5>("C3"); return 0; }
template <class T6> struct rr6 { typedef T6 t6; }; template <class T6> struct rr6<T6 &> { typedef T6 t6; }; template <class T6> constexpr typename rr6<T6>::t6 &&mv6(T6 &&x6) { return static_cast<typename rr6<T6>::t6 &&>(x6); }
struct M6 { int k6; M6() : k6(0) { } M6(int x6) : k6(x6) { } M6(const M6 &o6) : k6(o6.k6) { printf("cc "); } M6(M6 &&o6) : k6(o6.k6) { o6.k6 = -1; printf("mc "); } M6 &operator=(const M6 &o6) { k6 = o6.k6; printf("ca "); return *this; } M6 &operator=(M6 &&o6) { k6 = o6.k6; o6.k6 = -2; printf("ma "); return *this; } };
struct N6 { int k6 = 1; N6() = default; N6(const N6 &o6) : k6(o6.k6) { printf("ncc "); } N6 &operator=(const N6 &o6) { k6 = o6.k6; printf("nca "); return *this; } };
struct Z6 { Z6() = default; Z6(Z6 &&) { printf("zmc "); } Z6 &operator=(Z6 &&) { printf("zma "); return *this; } Z6(const Z6 &) = default; Z6 &operator=(const Z6 &) = default; };
struct C0_6 : Z6 { C0_6() = default; C0_6(const C0_6 &o6) : Z6(o6) { printf("C0cc "); } C0_6(C0_6 &&) = default; C0_6 &operator=(const C0_6 &) = default; };
struct C1_6 : M6 { M6 m0_6; Z6 m1_6; C1_6() = default; C1_6(C1_6 &&) = default; C1_6 &operator=(C1_6 &&) = default; };
struct C2_6 : C0_6 { C2_6() = default; C2_6 &operator=(const C2_6 &o6) { C0_6::operator=(o6); printf("C2ca "); return *this; } C2_6 &operator=(C2_6 &&) = default; ~C2_6() = default; };
struct C3_6 { int i0_6; M6 m1_6; C3_6() = default; C3_6 &operator=(const C3_6 &) = default; C3_6 &operator=(C3_6 &&) = default; ~C3_6() { printf("~C3 "); } };
struct C4_6 { C4_6() = default; C4_6(const C4_6 &o6) { printf("C4cc "); } C4_6 &operator=(C4_6 &&) = default; };
template <class T6> T6 give6(T6 x6) { return x6; }
template <class T6> T6 mk6() { T6 x6; return x6; }
template <class T6> struct Box6 { T6 t6; int z6 = 3; };
template <class T6> void run6(const char *n6) {
  constexpr bool cc6 = __is_constructible(T6, const T6 &), mc6 = __is_constructible(T6, T6 &&), ca6 = __is_assignable(T6 &, const T6 &), ma6 = __is_assignable(T6 &, T6 &&);
  printf("%s %d%d%d%d\n", n6, cc6, mc6, ca6, ma6); T6 x6, y6;
  if constexpr (cc6) { T6 a6 = x6; printf("| "); T6 b6(x6); printf("| "); T6 c6{x6}; printf("| "); Box6<T6> q6{x6}; Box6<T6> r6 = q6; printf("| "); T6 ar6[2] = {x6, x6}; (void)ar6; printf("\n"); }
  if constexpr (mc6) { T6 a6 = mv6(x6); printf("| "); T6 b6 = mk6<T6>(); printf("| "); T6 c6 = give6(mk6<T6>()); printf("| "); T6 d6 = give6(mv6(a6)); printf("| "); Box6<T6> q6{mk6<T6>()}; Box6<T6> r6 = mv6(q6); printf("| "); auto l6 = [t6 = mv6(d6)]() mutable { return mv6(t6); }; T6 e6 = l6(); printf("\n"); }
  if constexpr (ca6) { x6 = y6; printf("| "); Box6<T6> q6, r6; q6 = r6; printf("| "); T6 ar6[2], as6[2]; for (int i6 = 0; i6 < 2; i6++) ar6[i6] = as6[i6]; printf("\n"); }
  if constexpr (ma6) { x6 = mv6(y6); printf("| "); x6 = T6(); printf("| "); Box6<T6> q6, r6; q6 = mv6(r6); printf("| "); if constexpr (mc6) x6 = mk6<T6>(); printf("\n"); }
}
int go6() { run6<M6>("M"); run6<N6>("N"); run6<Z6>("Z"); run6<C0_6>("C0"); run6<C1_6>("C1"); run6<C2_6>("C2"); run6<C3_6>("C3"); run6<C4_6>("C4"); return 0; }
template <class T7> struct rr7 { typedef T7 t7; }; template <class T7> struct rr7<T7 &> { typedef T7 t7; }; template <class T7> constexpr typename rr7<T7>::t7 &&mv7(T7 &&x7) { return static_cast<typename rr7<T7>::t7 &&>(x7); }
struct M7 { int k7; M7() : k7(0) { } M7(int x7) : k7(x7) { } M7(const M7 &o7) : k7(o7.k7) { printf("cc "); } M7(M7 &&o7) : k7(o7.k7) { o7.k7 = -1; printf("mc "); } M7 &operator=(const M7 &o7) { k7 = o7.k7; printf("ca "); return *this; } M7 &operator=(M7 &&o7) { k7 = o7.k7; o7.k7 = -2; printf("ma "); return *this; } };
struct N7 { int k7 = 1; N7() = default; N7(const N7 &o7) : k7(o7.k7) { printf("ncc "); } N7 &operator=(const N7 &o7) { k7 = o7.k7; printf("nca "); return *this; } };
struct Z7 { Z7() = default; Z7(Z7 &&) { printf("zmc "); } Z7 &operator=(Z7 &&) { printf("zma "); return *this; } Z7(const Z7 &) = default; Z7 &operator=(const Z7 &) = default; };
struct C0_7 : M7, N7 { int i0_7 = 3; int i1_7 = 2; int i2_7; C0_7() = default; C0_7(C0_7 &&o7) : M7(mv7(o7)), N7(mv7(o7)), i0_7(mv7(o7.i0_7)), i1_7(mv7(o7.i1_7)), i2_7(mv7(o7.i2_7)) { printf("C0mc "); } C0_7 &operator=(C0_7 &&) = default; ~C0_7() { printf("~C0 "); } };
struct C1_7 : public C0_7 { C0_7 m0_7; C1_7() = default; C1_7(C1_7 &&) = default; C1_7 &operator=(const C1_7 &) = default; C1_7 &operator=(C1_7 &&o7) { C0_7::operator=(mv7(o7)); m0_7 = mv7(o7.m0_7); printf("C1ma "); return *this; } ~C1_7() { printf("~C1 "); } };
struct C2_7 { C0_7 m0_7; int i1_7; C2_7() = default; C2_7 &operator=(const C2_7 &) = default; C2_7 &operator=(C2_7 &&) = default; ~C2_7() { printf("~C2 "); } };
struct C3_7 { C3_7() = default; C3_7(C3_7 &&) = default; };
struct C4_7 { M7 m0_7; C4_7() = default; C4_7(const C4_7 &o7) : m0_7(o7.m0_7) { printf("C4cc "); } };
template <class T7> T7 give7(T7 x7) { return x7; }
template <class T7> T7 mk7() { T7 x7; return x7; }
template <class T7> struct Box7 { T7 t7; int z7 = 3; };
template <class T7> void run7(const char *n7) {
  constexpr bool cc7 = __is_constructible(T7, const T7 &), mc7 = __is_constructible(T7, T7 &&), ca7 = __is_assignable(T7 &, const T7 &), ma7 = __is_assignable(T7 &, T7 &&);
  printf("%s %d%d%d%d\n", n7, cc7, mc7, ca7, ma7); T7 x7, y7;
  if constexpr (cc7) { T7 a7 = x7; printf("| "); T7 b7(x7); printf("| "); T7 c7{x7}; printf("| "); Box7<T7> q7{x7}; Box7<T7> r7 = q7; printf("| "); T7 ar7[2] = {x7, x7}; (void)ar7; printf("\n"); }
  if constexpr (mc7) { T7 a7 = mv7(x7); printf("| "); T7 b7 = mk7<T7>(); printf("| "); T7 c7 = give7(mk7<T7>()); printf("| "); T7 d7 = give7(mv7(a7)); printf("| "); Box7<T7> q7{mk7<T7>()}; Box7<T7> r7 = mv7(q7); printf("| "); auto l7 = [t7 = mv7(d7)]() mutable { return mv7(t7); }; T7 e7 = l7(); printf("\n"); }
  if constexpr (ca7) { x7 = y7; printf("| "); Box7<T7> q7, r7; q7 = r7; printf("| "); T7 ar7[2], as7[2]; for (int i7 = 0; i7 < 2; i7++) ar7[i7] = as7[i7]; printf("\n"); }
  if constexpr (ma7) { x7 = mv7(y7); printf("| "); x7 = T7(); printf("| "); Box7<T7> q7, r7; q7 = mv7(r7); printf("| "); if constexpr (mc7) x7 = mk7<T7>(); printf("\n"); }
}
int go7() { run7<M7>("M"); run7<N7>("N"); run7<Z7>("Z"); run7<C0_7>("C0"); run7<C1_7>("C1"); run7<C2_7>("C2"); run7<C3_7>("C3"); run7<C4_7>("C4"); return 0; }
template <class T8> struct rr8 { typedef T8 t8; }; template <class T8> struct rr8<T8 &> { typedef T8 t8; }; template <class T8> constexpr typename rr8<T8>::t8 &&mv8(T8 &&x8) { return static_cast<typename rr8<T8>::t8 &&>(x8); }
struct M8 { int k8; M8() : k8(0) { } M8(int x8) : k8(x8) { } M8(const M8 &o8) : k8(o8.k8) { printf("cc "); } M8(M8 &&o8) : k8(o8.k8) { o8.k8 = -1; printf("mc "); } M8 &operator=(const M8 &o8) { k8 = o8.k8; printf("ca "); return *this; } M8 &operator=(M8 &&o8) { k8 = o8.k8; o8.k8 = -2; printf("ma "); return *this; } };
struct N8 { int k8 = 1; N8() = default; N8(const N8 &o8) : k8(o8.k8) { printf("ncc "); } N8 &operator=(const N8 &o8) { k8 = o8.k8; printf("nca "); return *this; } };
struct Z8 { Z8() = default; Z8(Z8 &&) { printf("zmc "); } Z8 &operator=(Z8 &&) { printf("zma "); return *this; } Z8(const Z8 &) = default; Z8 &operator=(const Z8 &) = default; };
struct S8 { int k8; S8(int x8 = 3) : k8(x8) { } S8(const S8 &) = default; S8 &operator=(int x8) { k8 = x8; printf("si "); return *this; } template <class T8> S8 &operator=(const T8 *) { printf("st "); return *this; } };
struct V8 { int k8 = 2; virtual ~V8() { } virtual int id8() const { return 1; } V8() = default; V8(const V8 &o8) : k8(o8.k8) { printf("vcc "); } V8 &operator=(const V8 &o8) { k8 = o8.k8; printf("vca "); return *this; } };
struct C0_8 : public N8, V8 { V8 a0_8[2]; C0_8() = default; C0_8(const C0_8 &o8) : N8(o8), V8(o8) { printf("C0cc "); } C0_8(C0_8 &&) = default; C0_8 &operator=(C0_8 &&) = default; };
struct C1_8 { int i0_8; S8 m1_8; C0_8 a2_8[2]; C1_8() = default; C1_8(const C1_8 &o8) : i0_8(o8.i0_8), m1_8(o8.m1_8) { printf("C1cc "); } C1_8(C1_8 &&) = default; C1_8 &operator=(C1_8 &&) = default; ~C1_8() { printf("~C1 "); } };
struct C2_8 { Z8 m0_8; V8 m1_8; int i2_8 = 8; C2_8() = default; C2_8(C2_8 &&) = default; C2_8 &operator=(C2_8 &&o8) { m0_8 = mv8(o8.m0_8); m1_8 = mv8(o8.m1_8); i2_8 = mv8(o8.i2_8); printf("C2ma "); return *this; } ~C2_8() = default; };
struct C3_8 { S8 m0_8; V8 m1_8; Z8 m2_8; C3_8() = default; C3_8 &operator=(const C3_8 &) = default; };
struct C4_8 { M8 a0_8[2]; C4_8() = default; C4_8(const C4_8 &) = default; C4_8(C4_8 &&) = default; };
template <class T8> T8 give8(T8 x8) { return x8; }
template <class T8> T8 mk8() { T8 x8; return x8; }
template <class T8> struct Box8 { T8 t8; int z8 = 3; };
template <class T8> T8 pick8(bool b8, T8 x8, T8 y8) { return b8 ? x8 : y8; } template <class T8> struct Nest8 { Box8<T8> b8; T8 a8[2]; }; template <class T8> struct Der8 : T8 { int w8 = 1; };
template <class T8> void run8(const char *n8) {
  constexpr bool cc8 = __is_constructible(T8, const T8 &), mc8 = __is_constructible(T8, T8 &&), ca8 = __is_assignable(T8 &, const T8 &), ma8 = __is_assignable(T8 &, T8 &&);
  printf("%s %d%d%d%d\n", n8, cc8, mc8, ca8, ma8); T8 x8, y8;
  if constexpr (cc8) { T8 a8 = x8; printf("| "); T8 b8(x8); printf("| "); T8 c8{x8}; printf("| "); Box8<T8> q8{x8}; Box8<T8> r8 = q8; printf("| "); T8 ar8[2] = {x8, x8}; (void)ar8; printf("| "); T8 pk8 = pick8(true, x8, y8); printf("| "); Nest8<T8> n8{{x8}, {x8, x8}}; Nest8<T8> n2_8 = n8; printf("| "); T8 th8 = [&]() -> T8 { return x8; }(); const T8 &cr8 = x8; T8 f8 = cr8; printf("\n"); }
  if constexpr (mc8) { T8 a8 = mv8(x8); printf("| "); T8 b8 = mk8<T8>(); printf("| "); T8 c8 = give8(mk8<T8>()); printf("| "); T8 d8 = give8(mv8(a8)); printf("| "); Box8<T8> q8{mk8<T8>()}; Box8<T8> r8 = mv8(q8); printf("| "); auto l8 = [t8 = mv8(d8)]() mutable { return mv8(t8); }; T8 e8 = l8(); printf("| "); Nest8<T8> n8{{mk8<T8>()}, {mk8<T8>(), mk8<T8>()}}; Nest8<T8> n2_8 = mv8(n8); printf("| "); Der8<T8> dd8; Der8<T8> de8 = mv8(dd8); printf("\n"); }
  if constexpr (ca8) { x8 = y8; printf("| "); Box8<T8> q8, r8; q8 = r8; printf("| "); T8 ar8[2], as8[2]; for (int i8 = 0; i8 < 2; i8++) ar8[i8] = as8[i8]; printf("| "); Nest8<T8> n8, n2_8; n8 = n2_8; printf("| "); Der8<T8> dd8, de8; dd8 = de8; printf("| "); (x8 = y8) = y8; printf("\n"); }
  if constexpr (ma8) { x8 = mv8(y8); printf("| "); x8 = T8(); printf("| "); Box8<T8> q8, r8; q8 = mv8(r8); printf("| "); if constexpr (mc8) x8 = mk8<T8>(); printf("\n"); }
}
int go8() { run8<C0_8>("C0"); run8<C1_8>("C1"); run8<C2_8>("C2"); run8<C3_8>("C3"); run8<C4_8>("C4"); return 0; }
struct C4_9 { int i0_9; C4_9() = default; C4_9 &operator=(const C4_9 &o9) { i0_9 = o9.i0_9; printf("ca "); return *this; } }; template <class T9> struct Box9 { T9 t9; int z9 = 3; }; struct B2_9 { C4_9 t9; }; struct B3_9 { C4_9 a9[2]; };
struct D9 { C4_9 m9; D9(const C4_9 &c9) : m9(c9) { } }; struct E9 { C4_9 m9 = C4_9(); }; C4_9 g9() { C4_9 c9; c9.i0_9 = 7; return c9; } struct F9 : C4_9 { int k9; }; struct G9 { C4_9 m9; G9(const C4_9 &c9) : m9{c9} { } }; struct H9 { C4_9 m9; H9(const C4_9 &c9) { m9 = c9; } };
int go9() { C4_9 x9; x9.i0_9 = 4; printf("\na "); Box9<C4_9> q9{x9}; printf("\nb "); B2_9 r9{x9}; printf("\nc "); B3_9 s9{x9, x9}; printf("\nd "); D9 d9(x9); printf("\ne "); E9 e9; printf("\nf "); B2_9 h9{g9()}; printf("\ng "); C4_9 ar9[2] = {x9, g9()}; printf("\nh "); F9 f9{x9, 3}; printf("\ni "); B2_9 *p9 = new B2_9{x9}; printf("\nj "); auto l9 = [x9] { return x9.i0_9; }; printf("\nk "); G9 gg9(x9); printf("\nl "); H9 hh9(x9); printf("\nm "); B2_9 w9 = {x9}; B2_9 *u9 = new B2_9[2]{{x9}, {x9}}; printf("\n%d\n", (int)l9()); delete p9; delete[] u9; return 0; }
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
