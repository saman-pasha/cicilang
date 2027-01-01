extern "C" int printf(const char *, ...);
struct Q1 { }; enum class F1 { f0_1 }; template <class X1> int f1(X1 &&, Q1 *) { return 2; } int go1() { f1(true, F1::f0_1); }
struct Q2 { }; template <class X2> int f2(X2 &&, Q2 *) { return 2; } int go2() { f2(1, 1l); }
struct Q3 { }; template <class X3> int f3(X3 *, const Q3 &) { return 1; } template <class X3> int f3(X3 &&, Q3 *) { return 2; } int go3() { f3(1, 1l); }
struct Q4 { }; template <class X4> int f4(X4 *, const Q4 &) { return 1; } template <class X4> int f4(X4 &&, Q4 *) { return 2; } int go4() { f4(1, Q4()); }
template <class X5> int f5(X5, int *) { return 2; } template <class X5> int f5(X5, int, int) { return 2; } int go5() { f5(1, 2.5); }
template <class X6> int f6(X6, int *) { return 2; } template <class X6> int f6(X6 *, double *) { return 3; } int go6() { double d6; f6(1, &d6); }
struct P7 { int a7 = 1; double b7 = 2; }; struct T7 : P7 { int d7 = 0; }; enum E7 { e0_7 }; int f7(T7) { return 1; } int f7(const E7 &) { return 2; } int go7() { return f7({"s", 1}); }
struct P8 { int a8; double b8; }; struct T8 { P8 p8; int d8; }; int f8(T8) { return 1; } int go8() { return f8({"s", 1}); }
struct P9 { char a9[3]; double b9; }; struct T9 { P9 p9; int d9; }; int f9(T9) { return 1; } int go9() { return f9({"s", 1}) - 1; }
int main() { return 0; }
