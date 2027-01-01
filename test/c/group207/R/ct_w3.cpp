extern "C" int printf(const char *, ...);
struct P1 { auto f1(int x1) { if (x1) return 1; return 2.5; } int f1(double) { return 1; } auto g1(int) { if (1) return 1L; return 2; } };
int go2(){ auto d2 = [](int x2) 5; }
int go3(){ auto d3 = []() -> int 5; }
int go4(){ auto d4 = []()
   ; int y4 = 1; return y4; }
int go5(){ auto d5 = [] <class T5> (T5 t5) const { }; }
int go6(){ auto d6 = [] <class T6> { }; }
int go7(){ auto d7 = []() override { }; }
int go8(){ auto d8 = []() volatile { return 1; }; return 0; }
int go9(){ auto d9 = []() volatile { return 1; };
  return nope9; }
int go10(){
  auto d10 = []() volatile { return 1; };
  return nope10; }
int go11(){ auto d11 = []() noexcept int { return 1; }; int k11 = nope11; }
int go12(){ return [](int x12) 5; }
int go13(){ auto d13 = [](int x13)
     5;
  return nope2_13; }
int go14() { int c14 = 0; auto l14 = [&c14] { return c14; }; using L14 = decltype(l14); L14 l2_14; }
int go15() { auto l15 = [] { return 1; }; decltype(l15) l2_15; }
int go16() { int c16 = 0; auto l16 = [&c16] { return c16; }; auto m16 = l16; m16 = l16; }
int go17() { auto l17 = [] { return 1; }; auto m17 = l17; m17 = l17; }
int go18() { int c18 = 0; auto l18 = [=] { return 1; }; auto m18 = l18; m18 = static_cast<decltype(l18) &&>(l18); }
struct S19 { int k19 = 2; void f19() { auto l19 = [this] { return k19; }; decltype(l19) z19; auto m19 = l19;
   m19 = l19; } };
struct B20 { int k20; }; struct S20 : B20 { int f20() { return [a20 = k20, c20 = kk20]{ return a20; }(); } };
int f21() { return [a21 = nope21]{ return a21; }(); }
struct S22 { int f22() {
    return [a22 =
       nope22]{ return a22; }(); } };
int main() { return 0; }
