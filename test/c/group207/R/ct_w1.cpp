extern "C" int printf(const char *, ...);
int go1(){ int k1 = 0; auto d1 = [k1](this auto &&self1) mutable { }; }
int go2(){ auto d2 = [](this auto self2) mutable { }; }
int go3(){ auto d3 = [](this auto self3, int) static { }; }
int go4(){ int k4 = 0; auto d4 = [&k4](this auto self4) mutable -> int { return k4; }; d4(); }
struct S5 { int f5(this S5 s5) const { return 1; } };
struct S6 { static int f6(this S6 s6) { return 1; } };
struct S7 { virtual int f7(this S7 s7) { return 1; } };
struct S8 { int f8(this S8 s8) & { return 1; } int g8(this S8 s8) volatile { return 1; } };
int go9(){ int k9 = 0; auto d9 = [k9]() static { }; }
int go10(){ auto d10 = []() static mutable { }; }
int go11(){ auto d11 = []() mutable static { }; }
int go12(){ auto d12 = []() mutable mutable { }; }
int go13(){ auto d13 = []() constexpr constexpr { }; }
int go14(){ auto d14 = []() constexpr consteval { }; }
int go15(){ auto d15 = []() static static { }; }
int go16(){ auto d16 = []() consteval consteval { }; }
int go17(){ int k17 = 0; auto d17 = [=]() static { }; auto e17 = [&]() static { }; }
int go18(){ auto d18 = []() static { return 1; }; return d18(); }
int go19(){ auto d19 = []() volatile { return 1; }; return d19(); }
int go20(){ auto d20 = []() const { return 1; }; return d20(); }
int go21(){ auto d21 = []() consteval constexpr { }; }
int go22(){ auto d22 = []() virtual { }; }
int go23(){ auto cnt23=[n23=0](this const auto &self23){ return ++n23; }; cnt23(); }
int go24(){ auto cnt24=[n24=0](this auto self24){ return ++n24; }; cnt24(); int k24 = 0; auto d24 = [k24](this auto &&self24) mutable { }; }
int go25(){ int k25 = 0; auto d25 = [k25](this auto self25) static mutable { }; }
int go26(){ int k26 = 0; auto d26 = [k26]() static mutable { }; }
int go27(){ int k27 = 0; auto d27 = [] mutable { }; auto e27 = [] static { }; auto f27 = [] constexpr { }; }
int main() { return 0; }
