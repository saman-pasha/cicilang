extern "C" int printf(const char *, ...);
struct S1 { int v1; auto g1(this auto s1) { return s1.v1; } }; struct D1 : S1 {};
int go1() { D1 d1{{4}}; return d1.g1(); }
struct S2 { int v2; template <class T2> int g2(this T2 s2) { return sizeof(T2); } }; struct D2 : S2 { int w2[3]; };
int go2() { D2 d2{}; S2 s2{}; return d2.g2() + s2.g2(); }
struct S3 { int v3; template <class T3> int g3(this const T3 &s3) { return sizeof(T3); } }; struct D3 : S3 { int w3[3]; };
int go3() { D3 d3{}; return d3.g3(); }
struct S4 { int v4; int g4(this S4 s4) { return s4.v4; } }; struct D4 : S4 { int w4[3]; };
int go4() { D4 d4{{6}}; return d4.g4(); }
struct B5 { int z5 = 3; }; struct S5 { int v5; int g5(this auto &&s5, int k5) { return s5.w5[1] + k5; } }; struct D5 : B5, S5 { int w5[3]; };
int go5() { D5 d5{{}, {6}, {7, 8, 9}}; D5 *p5 = &d5; return d5.g5(1) * 10 + p5->g5(2) + D5{{}, {1}, {2, 3, 4}}.g5(3); }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
}
