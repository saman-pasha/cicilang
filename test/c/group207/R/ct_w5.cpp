extern "C" int printf(const char *, ...);
struct P1 { int a1,b1; }; int go1(){ constexpr auto [x1,y1]=P1{1,2}; return x1; }
struct P2 { int a2,b2; }; constexpr auto [x2,y2]=P2{1,2}; int go2() { return y2; }
struct P3 { int a3,b3; }; int go3(){ static constexpr auto [x3,y3]=P3{1,2}; return x3; }
struct P4 { int a4,b4; }; int go4(){ constinit static auto [x4,y4]=P4{1,2}; return x4; }
struct P5 { int a5,b5; }; int go5(){ constexpr auto [x5,y5]=P5{1,2}; x5 = 3; static_assert(x5 == 2); return x5; }
struct P6 { int a6,b6; }; int go6(){ extern auto [x6,y6]=P6{1,2}; return x6; }
int main() { return 0; }
