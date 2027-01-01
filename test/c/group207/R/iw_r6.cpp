extern "C" int printf(const char *, ...);
namespace n1 { struct S1 { struct T1 { static int z1; }; }; int S1::T1::z1 = 4; namespace k1 { using n1::S1; } } template <class T1> struct S1 { }; int go1() { return n1::k1::S1::T1::z1 - 4; }
namespace n2 { struct S2 { struct T2 { static int z2; }; }; int S2::T2::z2 = 4; namespace k2 { using n2::S2; } } struct S2 { }; int go2() { return n2::k2::S2::T2::z2 - 4; }
namespace n3 { struct S3 { struct T3 { static int z3; }; }; int S3::T3::z3 = 4; typedef S3 US3; } struct S3 { }; int go3() { return n3::US3::T3::z3 + n3::S3::T3::z3 - 8; }
namespace n4 { struct S4 { struct T4 { static int z4; }; }; int S4::T4::z4 = 4; namespace k4 { using n4::S4; struct W4 : S4 { }; } } struct S4 { }; namespace al4 = n4::k4; int go4() { return al4::W4::T4::z4 + n4::k4::W4::S4::T4::z4 - 8; }
namespace n5 { struct S5 { struct T5 { static int z5; }; static int y5; }; int S5::T5::z5 = 4; int S5::y5 = 3; namespace k5 { using n5::S5; } } struct S5 { }; int go5() { n5::k5::S5 s5; n5::k5::S5::T5 t5; return n5::k5::S5::y5 + t5.z5 + s5.y5 - 10; }
namespace n6 { struct S6 { struct T6 { static int z6; }; static int y6; }; int S6::T6::z6 = 4; int S6::y6 = 3; namespace k6 { using n6::S6; } } int go6() { n6::k6::S6 s6; n6::k6::S6::T6 t6; return n6::k6::S6::y6 + t6.z6 + s6.y6 + n6::k6::S6::T6::z6 - 14; }
struct S7 { static int z7; }; int S7::z7 = 1; namespace n7 { struct S7 { static int z7; int m7; }; int S7::z7 = 2; struct W7 : S7 { }; struct V7 : W7 { struct S7 { static int z7; }; int f7() { return S7::z7 + W7::S7::z7 + n7::S7::z7 + ::S7::z7; } }; int V7::S7::z7 = 5; } int go7() { n7::V7 v7; v7.W7::S7::m7 = 3; n7::W7 w7; w7.S7::m7 = 4; return n7::V7::S7::z7 + n7::W7::S7::z7 + n7::V7::W7::S7::z7 + v7.f7() + v7.m7 + w7.m7 - 26; }
struct Base8 { int k8 = 1; }; namespace lib8 { struct Base8 { int k8 = 2; virtual ~Base8() { } virtual int id8() { return 10; } }; struct Derived8 : Base8 { Derived8() : Base8() { } int id8() override { return Base8::id8() + Derived8::Base8::k8; } }; } int go8() { lib8::Derived8 d8; return d8.id8() + d8.Base8::k8 + d8.lib8::Base8::k8 - 16; }
struct S9 { static int z9; }; int S9::z9 = 1; namespace n9 { struct S9 { static int z9; int m9; }; int S9::z9 = 2; struct W9 : S9 { }; struct V9 : W9 { struct S9 { static int z9; }; int f9() { return S9::z9 * 1000 + W9::S9::z9 * 100 + n9::S9::z9 * 10 + ::S9::z9; } }; int V9::S9::z9 = 5; } int go9() { n9::V9 v9; v9.W9::S9::m9 = 3; n9::W9 w9; w9.S9::m9 = 4; printf("%d %d %d %d %d %d\n", n9::V9::S9::z9, n9::W9::S9::z9, n9::V9::W9::S9::z9, v9.f9(), v9.m9, w9.m9); return 0; }
struct S10 { static int z10; }; int S10::z10 = 1; namespace n10 { struct S10 { static int z10; }; int S10::z10 = 2; int f10() { return ::S10::z10; } struct V10 { struct S10 { static int z10; }; int f10() { return ::S10::z10 * 10 + S10::z10; } }; int V10::S10::z10 = 5; } int go10() { n10::V10 v10; printf("%d %d %d\n", n10::f10(), v10.f10(), ::S10::z10); return 0; }
struct S11 { static int z11; }; int S11::z11 = 1; struct V11 { struct S11 { static int z11; }; int f11() { return ::S11::z11 * 10 + S11::z11; } }; int V11::S11::z11 = 5; int go11() { V11 v11; printf("%d %d\n", v11.f11(), ::S11::z11); return 0; }
namespace m12 { int v12 = 1; } namespace n12 { int v12 = 7; struct K12 { struct In12 { int v12; }; int f12() { return v12; } }; } int go12() { n12::K12 k12; return k12.f12() + m12::v12 - 8; }
struct S13 { int z13 = 1; }; namespace n13 { struct S13 { int z13 = 2; }; int f13() { struct S13 { int z13 = 3; }; S13 s13; return s13.z13; } int g13() { S13 s13; return s13.z13; } int h13() { { struct S13 { int z13 = 4; }; S13 s13; if (s13.z13 != 4) return 0; } S13 s13; return s13.z13 + n13::S13().z13 + ::S13().z13; } } int go13() { return n13::f13() * 100 + n13::g13() * 10 + n13::h13() - 325; }
enum E14 { a14 = 1, b14 }; namespace n14 { enum E14 { a14 = 3, b14 }; struct K14 { enum E14 { a14 = 5, b14 }; int f14() { return a14 * 100 + n14::a14 * 10 + ::a14 + E14::b14 + n14::E14::b14 + ::E14::b14; } }; struct J14 { enum class E14 { a14 = 9 }; int f14() { return a14 * 10 + int(E14::a14); } }; } int go14() { return n14::K14().f14() - 543 + n14::J14().f14() - 39; }
typedef int T15; namespace n15 { typedef long T15; struct K15 { typedef char T15; int f15() { return sizeof(T15) * 100 + sizeof(n15::T15) * 10 + sizeof(::T15); } struct In15 { T15 t15; typedef short T2_15; }; int g15() { return sizeof(In15); } }; int f15() { typedef char T15[3]; return sizeof(T15); } } int go15() { return n15::K15().f15() - 184 + n15::K15().g15() - 1 + n15::f15() - 3; }
struct S16 { static int z16; }; int S16::z16 = 1; namespace n16 { struct S16 { static int z16; }; int S16::z16 = 2; struct V16 { struct S16 { static int z16; }; int f16(); struct W16 { int g16() { return S16::z16; } }; }; int V16::S16::z16 = 5; int V16::f16() { return S16::z16 * 10 + ::S16::z16; } } int go16() { return n16::V16().f16() - 51 + n16::V16::W16().g16() - 5; }
struct S17 { int z17 = 1; }; namespace n17 { struct S17 { int z17 = 2; }; struct B17 { struct S17 { int z17 = 3; }; }; struct D17 : B17 { int f17() { S17 s17; return s17.z17; } S17 s17; }; struct G17 : D17 { int f17() { return S17().z17 * 10 + n17::S17().z17; } }; } int go17() { n17::D17 d17; return d17.f17() + d17.s17.z17 + n17::G17().f17() - 38; }
struct P18 { int a18, b18; }; struct D18 : P18 { }; int go18() { D18 d18; d18.a18 = 1; d18.b18 = 2; P18 p18 = P18(d18); P18 q18(d18); P18 r18{d18}; P18 s18 = P18(D18(d18)); P18 t18(D18{d18}); P18 u18 = D18(d18); return p18.a18 + q18.b18 + r18.a18 + s18.b18 + t18.a18 + u18.b18 - 9; }
struct P19 { int a19, b19; }; struct D19 : P19 { }; D19 mk19() { D19 d19; d19.a19 = 1; d19.b19 = 2; return d19; } int go19() { P19 p19 = P19(mk19()); P19 q19(mk19()); P19 r19{mk19()}; P19 s19 = mk19(); return p19.a19 + q19.b19 + r19.a19 + s19.b19 - 6; }
struct P20 { int a20, b20; }; struct D20 : P20 { }; struct R20 { operator D20() const { D20 d20; d20.a20 = 9; d20.b20 = 8; return d20; } }; int go20() { R20 r20; P20 s20 = P20(D20(r20)); P20 t20 = D20(r20); P20 u20(D20{r20}); return s20.a20 + t20.b20 - 17; }
struct P21 { int a21, b21; }; struct D21 : P21 { }; D21 mk21() { D21 d21; d21.a21 = 1; d21.b21 = 2; return d21; } int go21() { D21 d21 = mk21(); P21 p21 = P21(d21); return p21.a21 - 1; }
struct P22 { int a22, b22; }; struct D22 : P22 { }; D22 mk22() { D22 d22; d22.a22 = 1; d22.b22 = 2; return d22; } int go22() { D22 d22 = mk22(); P22 p22(d22); return p22.a22 - 1; }
struct P23 { int a23, b23; }; struct D23 : P23 { }; D23 mk23() { D23 d23; d23.a23 = 1; d23.b23 = 2; return d23; } int go23() { D23 d23 = mk23(); P23 p23{d23}; return p23.a23 - 1; }
struct P24 { int a24, b24; }; struct D24 : P24 { }; D24 mk24() { D24 d24; d24.a24 = 1; d24.b24 = 2; return d24; } int go24() { D24 d24 = mk24(); P24 p24 = P24(D24(d24)); return p24.a24 - 1; }
struct P25 { int a25, b25; }; struct D25 : P25 { }; D25 mk25() { D25 d25; d25.a25 = 1; d25.b25 = 2; return d25; } int go25() { D25 d25 = mk25(); P25 p25(D25{d25}); return p25.a25 - 1; }
struct P26 { int a26, b26; }; struct D26 : P26 { }; D26 mk26() { D26 d26; d26.a26 = 1; d26.b26 = 2; return d26; } int go26() { D26 d26 = mk26(); P26 p26 = D26(d26); return p26.a26 - 1; }
struct P27 { int a27, b27; }; struct D27 : P27 { }; D27 mk27() { D27 d27; d27.a27 = 1; d27.b27 = 2; return d27; } int go27() { P27 p27 = P27(mk27()); return p27.a27 - 1; }
struct P28 { int a28, b28; }; struct D28 : P28 { }; D28 mk28() { D28 d28; d28.a28 = 1; d28.b28 = 2; return d28; } int go28() { P28 p28(mk28()); return p28.a28 - 1; }
struct P29 { int a29, b29; }; struct D29 : P29 { }; D29 mk29() { D29 d29; d29.a29 = 1; d29.b29 = 2; return d29; } int go29() { P29 p29{mk29()}; return p29.a29 - 1; }
struct P30 { int a30, b30; }; struct D30 : P30 { }; D30 mk30() { D30 d30; d30.a30 = 1; d30.b30 = 2; return d30; } int go30() { P30 p30 = mk30(); return p30.a30 - 1; }
struct P31 { int a31, b31; }; struct D31 : P31 { }; D31 mk31() { D31 d31; d31.a31 = 1; d31.b31 = 2; return d31; } int go31() { D31 d31 = mk31(); P31 p31; p31 = d31; p31 = mk31(); return p31.a31 - 1; }
struct P32 { int a32, b32; }; struct D32 : P32 { }; D32 mk32() { D32 d32; d32.a32 = 1; d32.b32 = 2; return d32; } int go32() { D32 d32 = mk32(); P32 p32 = static_cast<P32>(d32); return p32.a32 - 1 + P32(mk32()).b32 - 2 + P32{mk32()}.b32 - 2; }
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
}
