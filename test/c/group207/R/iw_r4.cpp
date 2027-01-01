#include <string>
extern "C" int printf(const char *, ...);
namespace n1 { struct S1 { S1() = default; S1(const S1 &) = default; int a1 = 1; int b1; }; struct C1 { operator S1() const { S1 s1; s1.a1 = 5; return s1; } }; struct X1 { explicit operator S1() const { S1 s1; s1.a1 = 7; return s1; } }; S1 g1{C1()}; S1 h1(X1{}); }
struct P1 { int a1, b1; }; struct Q1 { operator P1() const { return {3, 4}; } }; P1 gp1(Q1{}); struct D1 : P1 { }; struct R1 { operator D1() const { D1 d1; d1.a1 = 9; d1.b1 = 8; return d1; } };
int go1() { using namespace n1; S1 u1{C1()}; S1 v1(C1{}); S1 w1(X1{}); S1 x1{X1()}; C1 c1; S1 y1(c1), z1{c1}; static S1 t1{c1}; const S1 k1(c1); P1 p1(Q1{}); Q1 q1; P1 r1(q1); P1 s1 = P1(D1(R1())); P1 m1 = Q1{};
  printf("%d %d %d %d %d %d %d %d %d %d\n", g1.a1, h1.a1, u1.a1, v1.a1, w1.a1, x1.a1, y1.a1, z1.a1, t1.a1, k1.a1);
  printf("%d %d %d %d %d %d\n", gp1.a1, p1.b1, r1.a1, s1.b1, m1.a1, static_cast<P1>(q1).b1); return 0; }
struct P2 { int a2, b2; }; struct Q2 { operator P2() const { return {3, 4}; } }; int go2() { P2 p2(Q2{}); return p2.a2 - 3; }
struct P3 { int a3, b3; }; struct Q3 { operator P3() const { return {3, 4}; } }; int go3() { Q3 q3; P3 r3(q3); return r3.b3 - 4; }
struct P4 { int a4, b4; }; struct Q4 { operator P4() const { return {3, 4}; } }; int go4() { P4 m4 = Q4{}; return m4.b4 - 4; }
struct P5 { int a5, b5; }; struct Q5 { operator P5() const { return {3, 4}; } }; int go5() { Q5 q5; return static_cast<P5>(q5).b5 - 4; }
struct P6 { int a6, b6; }; struct Q6 { operator P6() const { return {3, 4}; } }; int go6() { Q6 q6; static P6 r6(q6); P6 s6((Q6())); P6 *z6 = new P6(q6); int k6 = z6->b6 + s6.b6 + P6(q6).a6; delete z6; return r6.b6 + k6 - 15; }
struct P7 { int a7, b7; }; struct D7 : P7 { }; struct Q7 { operator P7() const { return {3, 4}; } }; struct H7 { P7 p7; H7() : p7(Q7{}) { } H7(const Q7 &q7) : p7(q7) { } }; int go7() { H7 h7; H7 j7{Q7{}}; return h7.p7.a7 + j7.p7.b7 - 7; }
struct P8 { int a8, b8; }; struct D8 : P8 { }; struct Q8 { operator P8() const { return {3, 4}; } }; int go8() { Q8 q8; P8 p8 = q8; return p8.a8 - 3; }
struct P9 { int a9, b9; }; struct D9 : P9 { }; struct Q9 { operator P9() const { return {3, 4}; } }; int go9() { Q9 q9; P9 p9 = (P9)q9; return p9.a9 - 3; }
struct P10 { int a10, b10; }; struct D10 : P10 { }; struct Q10 { operator P10() const { return {3, 4}; } }; int go10() { Q10 q10; P10 p10 = static_cast<P10>(Q10{}); return p10.a10 - 3; }
struct P11 { int a11, b11; }; struct D11 : P11 { }; struct Q11 { operator P11() const { return {3, 4}; } }; P11 g11(Q11{}); int go11() { return g11.a11 - 3; }
struct P12 { int a12, b12; }; struct D12 : P12 { }; struct Q12 { operator P12() const { return {3, 4}; } }; P12 g12 = P12(Q12{}); int go12() { return g12.a12 - 3; }
struct P13 { int a13, b13; }; struct D13 : P13 { }; struct Q13 { operator P13() const { return {3, 4}; } }; P13 g13 = Q13{}; int go13() { return g13.a13 - 3; }
struct P14 { int a14, b14; }; struct D14 : P14 { }; struct Q14 { operator P14() const { return {3, 4}; } }; int go14() { Q14 q14; return P14(q14).a14 - 3; }
struct P15 { int a15, b15; }; struct Q15 { operator P15() const { return {3, 4}; } }; P15 g15 = Q15{}; int go15() { return g15.a15 - 3; }
struct P16 { int a16, b16; }; struct Q16 { int k16 = 3; operator P16() const { return {k16, 4}; } }; P16 g16 = Q16{}; int go16() { return g16.a16 - 3; }
struct P17 { int a17, b17; }; struct Q17 { int k17; operator P17() const { return {k17, 4}; } }; Q17 q17{3}; P17 g17 = q17; int go17() { return g17.a17 - 3; }
struct P18 { int a18, b18; }; P18 f18() { return {3, 4}; } P18 g18 = f18(); int go18() { return g18.a18 - 3; }
struct Q19 { operator std::string() const { return "ab"; } }; std::string g19 = Q19{}; int go19() { return g19.size() - 2; }
struct P20 { int a20, b20; }; struct Q20 { operator P20() const { return {3, 4}; } }; namespace n20 { P20 g20 = Q20{}; } struct S20 { static P20 s20; }; P20 S20::s20 = Q20{}; int go20() { static P20 t20 = Q20{}; return n20::g20.a20 + S20::s20.b20 + t20.a20 - 10; }
struct P21 { int a21, b21; }; struct Q21 { int k21; operator P21() const { return {k21 + 1, 4}; } }; P21 g21 = Q21{3}; int go21() { return g21.a21 - 4; }
struct P22 { int a22, b22; }; struct Q22 { int k22; operator P22() const { return {k22 + 1, 4}; } }; int go22() { static P22 t22 = Q22{3}; return t22.a22 - 4; }
struct P23 { int a23, b23; }; struct Q23 { operator P23() const { return {7, 4}; } }; int go23() { static P23 t23 = Q23{}; return t23.a23 - 7; }
struct Q24 { operator int() const { return 7; } }; int g24 = Q24{}; int go24() { static int t24 = Q24{}; return t24 + g24 - 14; }
struct P25 { int a25, b25; }; struct Q25 { constexpr operator P25() const { return {7, 4}; } }; constexpr P25 g25 = Q25{}; int go25() { static_assert(g25.a25 == 7); return g25.a25 - 7; }
struct P26 { int a26, b26; }; struct Q26 { operator P26() const { return {7, 4}; } }; P26 g26[2] = {Q26{}, {1, 2}}; struct H26 { P26 p26; int k26; } h26 = {Q26{}, 3}; int go26() { return g26[0].a26 + g26[1].b26 + h26.p26.b26 + h26.k26 - 16; }
struct P27 { int a27, b27; }; struct Q27 { operator P27() const { return {7, 4}; } }; struct S27 { static inline P27 p27 = Q27{}; static P27 q27; P27 m27 = Q27{}; }; P27 S27::q27 = Q27{}; int go27() { S27 s27; return S27::p27.a27 + S27::q27.b27 + s27.m27.a27 - 18; }
struct P28 { int a28, b28; }; struct D28 : P28 { }; struct Q28 { operator P28() const { return {3, 4}; } }; int go28() { Q28 q28; P28 *p28 = new P28(q28), *r28 = new P28(Q28{}); int k28 = p28->a28 + r28->b28; delete p28; delete r28; return k28 - 7; }
struct P29 { int a29, b29; }; struct D29 : P29 { }; struct Q29 { explicit operator P29() const { return {3, 4}; } }; int go29() { Q29 q29; P29 *p29 = new P29(q29); int k29 = p29->a29; delete p29; return k29 - 3; }
struct P30 { int a30, b30; }; struct Q30 { operator P30() const { return {7, 4}; } }; struct S30 { static inline P30 p30 = Q30{}; }; int go30() { return S30::p30.a30 - 7; }
struct P31 { int a31, b31; }; struct Q31 { operator P31() const { return {7, 4}; } }; struct S31 { static P31 q31; }; P31 S31::q31 = Q31{}; int go31() { return S31::q31.b31 - 4; }
struct P32 { int a32, b32; }; struct Q32 { operator P32() const { return {7, 4}; } }; struct S32 { P32 m32 = Q32{}; }; int go32() { S32 s32; return s32.m32.a32 - 7; }
struct P33 { int a33, b33; }; struct Q33 { constexpr operator P33() const { return {7, 4}; } }; struct S33 { static constexpr P33 p33 = Q33{}; }; int go33() { return S33::p33.a33 - 7; }
struct P34 { int a34, b34; }; struct Q34 { operator P34() const { return {7, 4}; } }; Q34 q34; struct S34 { static inline P34 p34 = q34; static P34 r34; static P34 t34; }; P34 S34::r34 = q34; P34 S34::t34(q34); int go34() { return S34::p34.a34 - 7 + S34::r34.a34 - S34::t34.a34; }
struct P35 { int a35, b35; }; struct Q35 { operator int() const { return 7; } }; struct S35 { static inline int p35 = Q35{}; static int r35; static const int t35; }; int S35::r35 = Q35{}; const int S35::t35 = Q35{}; int go35() { return S35::p35 - 7 + S35::r35 - S35::t35; }
struct S36 { S36() = default; S36(const S36 &) = default; int a36 = 1; int b36; }; struct C36 { operator S36() const { S36 s36; s36.a36 = 5; return s36; } }; S36 g36{C36()}; int go36() { return g36.a36 - 5; }
struct S37 { S37() = default; S37(const S37 &) = default; int a37 = 1; int b37; }; struct C37 { operator S37() const { S37 s37; s37.a37 = 5; return s37; } }; S37 g37 = C37(); int go37() { return g37.a37 - 5; }
struct S38 { S38() = default; S38(const S38 &) = default; int a38 = 1; int b38; }; struct C38 { operator S38() const { S38 s38; s38.a38 = 5; return s38; } }; S38 g38 = S38(C38()); int go38() { return g38.a38 - 5; }
struct S39 { int a39 = 1; int b39; }; struct C39 { operator S39() const { S39 s39; s39.a39 = 5; return s39; } }; S39 g39 = S39(C39()); int go39() { return g39.a39 - 5; }
struct S40 { int a40 = 1; int b40; }; struct C40 { int k40; operator S40() const { S40 s40; s40.a40 = k40; return s40; } }; C40 c40{5}; S40 g40 = S40(c40); S40 h40 = c40; S40 i40(c40); int go40() { return g40.a40 + h40.a40 + i40.a40 - 15; }
struct S41 { S41() = default; S41(const S41 &) = default; int a41 = 1; int b41; }; struct C41 { operator S41() const { S41 s41; s41.a41 = 5; return s41; } }; int go41() { C41 c41; static S41 t41 = S41(c41); return t41.a41 - 5; }
struct S42 { S42() = default; S42(const S42 &) = default; int a42 = 1; int b42; }; struct C42 { operator S42() const { S42 s42; s42.a42 = 5; return s42; } }; int go42() { C42 c42; const S42 k42(c42); return k42.a42 - 5; }
struct S43 { S43() = default; S43(const S43 &) = default; int a43 = 1; int b43; }; struct C43 { operator S43() const { S43 s43; s43.a43 = 5; return s43; } }; int go43() { C43 c43; static S43 t43(c43); return t43.a43 - 5; }
struct S44 { S44() = default; S44(const S44 &) = default; int a44 = 1; int b44; }; struct C44 { operator S44() const { S44 s44; s44.a44 = 5; return s44; } }; S44 g44 = (S44)C44(); int go44() { return g44.a44 - 5; }
struct S45 { S45() = default; S45(const S45 &) = default; int a45 = 1; int b45; }; struct C45 { operator S45() const { S45 s45; s45.a45 = 5; return s45; } }; S45 g45 = static_cast<S45>(C45()); int go45() { return g45.a45 - 5; }
struct S46 { S46() = default; S46(const S46 &) = default; int a46 = 1; int b46; }; struct C46 { operator S46() const { S46 s46; s46.a46 = 5; return s46; } }; C46 c46; S46 g46 = (S46)c46; int go46() { return g46.a46 - 5; }
struct C47 { int k47; operator int() const { return k47; } C47(int q47) : k47(q47) { } }; int g47 = (int)C47(4); int h47 = C47(5); int go47() { return g47 + h47 - 9; }
struct C48 { int k48; int get() const { return k48; } C48(int q48) : k48(q48) { } }; int g48 = C48(4).get(); int go48() { return g48 - 4; }
struct S49 { S49() = default; S49(const S49 &) = default; int a49 = 1; int b49; }; struct C49 { operator S49() const { S49 s49; s49.a49 = 5; return s49; } }; int go49() { S49 s49 = S49(C49()); return s49.a49 - 5; }
struct S50 { S50() = default; S50(const S50 &) = default; int a50 = 1; int b50; }; struct C50 { operator S50() const { S50 s50; s50.a50 = 5; return s50; } }; int go50() { S50 t50 = C50(); return t50.a50 - 5; }
struct S51 { S51() = default; S51(const S51 &) = default; int a51 = 1; int b51; }; struct C51 { operator S51() const { S51 s51; s51.a51 = 5; return s51; } }; int go51() { S51 u51{C51()}; return u51.a51 - 5; }
struct S52 { S52() = default; S52(const S52 &) = default; int a52 = 1; int b52; }; struct C52 { operator S52() const { S52 s52; s52.a52 = 5; return s52; } }; int go52() { S52 v52 = S52{C52{}}; return v52.a52 - 5; }
struct S53 { S53() = default; S53(const S53 &) = default; int a53 = 1; int b53; }; struct C53 { operator S53() const { S53 s53; s53.a53 = 5; return s53; } }; int go53() { S53 w53{C53{}}; return w53.a53 - 5; }
struct S54 { S54() = default; S54(const S54 &) = default; int a54 = 1; int b54; }; struct C54 { operator S54() const { S54 s54; s54.a54 = 5; return s54; } }; int go54() { S54 x54 = {C54()}; return x54.a54 - 5; }
struct S55 { S55() = default; S55(const S55 &) = default; int a55 = 1; int b55; }; struct C55 { operator S55() const { S55 s55; s55.a55 = 5; return s55; } }; int go55() { S55 x55(C55{}); C55 c55; S55 y55(c55); S55 z55 = S55(c55); return x55.a55 + y55.a55 + z55.a55 - 15; }
struct S56 { S56(const S56 &) = delete; S56(S56 &&) = default; S56(int q56) : a56(q56) { } int a56; }; struct C56 { operator S56() const { return S56(5); } }; int go56() { S56 s56 = S56(C56()); S56 t56{C56()}; S56 u56 = S56{C56()}; S56 v56(C56{}); return s56.a56 + t56.a56 + u56.a56 + v56.a56 - 20; }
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
  printf(" = %d\n", go30());
  printf(" = %d\n", go31());
  printf(" = %d\n", go32());
  printf(" = %d\n", go33());
  printf(" = %d\n", go34());
  printf(" = %d\n", go35());
  printf(" = %d\n", go36());
  printf(" = %d\n", go37());
  printf(" = %d\n", go38());
  printf(" = %d\n", go39());
  printf(" = %d\n", go40());
  printf(" = %d\n", go41());
  printf(" = %d\n", go42());
  printf(" = %d\n", go43());
  printf(" = %d\n", go44());
  printf(" = %d\n", go45());
  printf(" = %d\n", go46());
  printf(" = %d\n", go47());
  printf(" = %d\n", go48());
  printf(" = %d\n", go49());
  printf(" = %d\n", go50());
  printf(" = %d\n", go51());
  printf(" = %d\n", go52());
  printf(" = %d\n", go53());
  printf(" = %d\n", go54());
  printf(" = %d\n", go55());
  printf(" = %d\n", go56());
}
