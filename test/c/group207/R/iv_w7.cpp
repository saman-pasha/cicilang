extern "C" int printf(const char *, ...);
int &a1[3];
int &(*b2)[3];
typedef int &T3[3];
int &*p4;
int &&*q4;
struct S5 { int &m5[2]; int &*n5; };
void f6(int &x6[3]);
void g6(int &*x6);
int &*h7();
struct S8 { int &m8[2]; };
struct S9 { int &*n9; };
struct S10 { int &m10[2]; void f10(); };
struct S11 { int &*n11; void f11(); };
struct S12 { int &*h12(); void g12(int &*x12); void k12(int &y12[3]); typedef int &T12[2]; static int &*s12; };
int k13 = 1;
auto l13 = [=] { return k13; };
auto l2_13 = [&] { return k13; };
auto l3_13 = [=]() { return 1; }();
auto l4_13 = [] { return k13; };
struct S13 { int v13 = [=] { return 1; }(); int w13 = [&] { return v13; }(); static inline int z13 = [=] { return 2; }(); };
int f13(int a13 = [=] { return 3; }()) { auto q13 = [=] { return a13; }; return q13(); }
namespace n13 { int m13 = [&] { return 4; }(); }
auto l5_13 = [] { return [=] { return k13; }(); };
template <class T13> T13 tv13 = [=] { return T13(1); }();
int go13() { static int s13 = [&] { return 5; }(); return s13 + f13(); }
struct S14 { S14(int = 1) = default; };
struct S1_14 { S1_14(int = 1, char = 2) = default; };
struct S2_14 { S2_14(const S2_14 &, int = 1) = default; };
struct S3_14 { S3_14(S3_14 &&, int = 1) = default; };
struct S4_14 { S4_14(int) = default; };
struct S5_14 { S5_14(S5_14 &) = default; };
struct S6_14 { S6_14(const S6_14 &&) = default; };
struct S7_14 { S7_14(volatile S7_14 &) = default; };
struct T1_14 { void operator=(const T1_14 &) = default; };
struct T2_14 { T2_14 operator=(const T2_14 &) = default; };
struct T3_14 { const T3_14 &operator=(const T3_14 &) = default; };
struct T4_14 { T4_14 &operator=(T4_14) = default; };
struct T5_14 { T5_14 &operator=(const T5_14 &&) = default; };
struct T6_14 { T6_14 &operator=(const T6_14 &) const = default; };
struct T7_14 { T7_14 &operator=(T7_14 &) = default; };
struct T8_14 { int operator=(T8_14 &&) = default; };
struct T9_14 { T9_14 &operator=(int) = default; };
struct U1_14 { ~U1_14() = default; U1_14() = default; void f14() = default; };
struct U2_14 { U2_14 &operator=(const U2_14 &) volatile = default; };
int go14() { }
int main() { return 0; }
