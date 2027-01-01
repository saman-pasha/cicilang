extern "C" int printf(const char *, ...);
struct S1 {
  constexpr S1() { }
  constexpr S1(int k1) : v1(k1) { }
  constexpr S1(int a1, int b1) : S1(a1 + b1) { }
  constexpr S1(char c1, int a1, int b1) { v1 = c1; }
  int v1;
};
constexpr S1 a1(1);
constexpr S1 b1(1, 2);
constexpr S1 c1('a', 1, 2);
constexpr S1 d1{};
constexpr S1 e1;
struct P1 { int x1, y1; }; constexpr P1 p1{}; constexpr P1 q1 = {1}; struct W1 { P1 p1; constexpr W1() { } };
constexpr W1 w1;
struct A2 { mutable int v2; int w2; constexpr A2(int x2) : v2(x2), w2(x2) { } constexpr int get2() const { return v2; } constexpr int gw2() const { return w2; } constexpr int bump2() const { v2++; return v2; } };
constexpr A2 a2(1);
static_assert(a2.gw2() == 1);
static_assert(a2.get2() == 1);
constexpr int f2() { const A2 x2(3); x2.bump2(); return x2.get2(); }
static_assert(f2() == 4);
constexpr int k2 = a2.v2;
struct A3 { int v3; int w3; };
constexpr A3 a3{1, 0};
constexpr int g3(const A3 &x3) { return 1 / x3.w3; }
static_assert(g3(a3) == 1);
constexpr int h3(const A3 *x3) { return 1 / x3->w3; }
static_assert(h3(&a3) == 1);
constexpr int k3(A3 x3) { return 1 / x3.w3; }
static_assert(k3(a3) == 1);
static_assert(k3(A3{3, 0}) == 1);
struct A4 { mutable int v4; int w4; constexpr A4(int x4) : v4(x4), w4(x4) { } constexpr int get4() const { return v4; } constexpr int gw4() const { return w4; } constexpr int bump4() const { v4++; return v4; } };
constexpr A4 a4(1);
static_assert(a4.gw4() == 1);
static_assert(a4.get4() == 1);
constexpr int f4() { const A4 x4(3); x4.bump4(); return x4.get4(); }
static_assert(f4() == 4);
constexpr int k4 = a4.v4;
struct A5 { int v5; int w5; };
constexpr A5 a5{1, 0};
constexpr int g5(const A5 &x5) { return 1 / x5.w5; }
static_assert(g5(a5) == 1);
constexpr int h5(const A5 *x5) { return 1 / x5->w5; }
static_assert(h5(&a5) == 1);
constexpr int k5(A5 x5) { return 1 / x5.w5; }
static_assert(k5(a5) == 1);
static_assert(k5(A5{3, 0}) == 1);
int main() { return 0; }
