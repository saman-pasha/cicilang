extern "C" int printf(const char *, ...);
struct A1 { struct B1; int o1 = 1; }; struct A1::B1 : A1 { int z1 = 4; };
int go1(){ A1::B1 d1; return d1.o1 + d1.z1; }
struct A2 { struct B2; }; struct A2::B2 { int v2=2; struct C2; }; struct A2::B2::C2 { int w2=3; };
int go2(){ A2::B2::C2 c2; return c2.w2; }
struct A3 { struct B3 { int v3=2; struct C3; }; }; struct A3::B3::C3 : A3::B3 { int w3=3; };
int go3(){ A3::B3::C3 c3; return c3.w3 + c3.v3; }
struct A4 { struct B4 { int v4=2; struct C4; }; }; struct A4::B4::C4 : B4 { int w4=3; };
int go4(){ A4::B4::C4 c4; return c4.w4 + c4.v4; }
struct A5 { struct B5; }; struct A5::B5 { int v5=2; struct C5; }; struct A5::B5::C5 : A5::B5 { int w5=3; };
int go5(){ A5::B5::C5 c5; return c5.w5 + c5.v5; }
struct A6 { struct B6; int o6 = 1; struct B2_6; }; struct A6::B6 { int v6=2; struct C6; }; struct A6::B6::C6 : B6 { int w6=3; }; struct A6::B2_6 : A6 { int z6 = 4; B6 b6; };
int go6(){ A6::B6::C6 c6; A6::B2_6 d6; return c6.v6 * 10 + c6.w6 + d6.o6 + d6.z6 + d6.b6.v6; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
}
