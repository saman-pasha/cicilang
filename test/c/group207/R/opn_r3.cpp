extern "C" int printf(const char *, ...);
struct V1 { int k; };
template <class T> int f1(T a) { return a < 3; }
bool operator<(V1 a, int b) { return 1; }
int go1() { return f1(V1{1}); }
struct V2 { int k; };
bool operator<(V2 a, long b) { return 0; }
int f2(V2 a) { return a < 3; }
bool operator<(V2 a, int b) { return 1; }
int go2() { return f2(V2{1}); }
struct V3 { int k; };
bool operator<(V3 a, int b);
int f3(V3 a) { return a < 3; }
bool operator<(V3 a, int b) { return 1; }
int go3() { return f3(V3{1}); }
struct V4 { int k; friend bool operator<(V4 a, int b); };
int f4(V4 a) { return a < 3; }
bool operator<(V4 a, int b) { return 1; }
int go4() { return f4(V4{1}); }
struct V5 { int k; friend bool operator<(V5 a, int b) { return 1; } int m() { return *this < 3; } };
int f5(V5 a) { return a < 3; }
int go5() { return f5(V5{1}) + V5{1}.m(); }
struct V6 { int k; };
V6 &operator+=(V6 &a, int b); V6 operator++(V6 &a, int);
int f6(V6 a) { a += 3; a++; return a.k; }
V6 &operator+=(V6 &a, int b) { a.k += b; return a; } V6 operator++(V6 &a, int) { a.k++; return a; }
int go6() { return f6(V6{1}); }
struct V7 { int k; };
template <class T> struct W7 { T t; int m() { return t < 3; } };
bool operator<(V7 a, int b) { return 1; }
int go7() { return W7<V7>{V7{1}}.m(); }
struct V8 { int k; };
bool operator<(V8 a, int b) { return 1; }
bool g8 = V8{1} < 3; auto l8 = [](V8 a) { return a < 3; };
int go8() { static bool h = V8{2} < 3; return g8 + l8(V8{1}) + h; }
struct V9 { int k; };
V9 operator++(V9 &a, int);
int f9(V9 a) { a++; return a.k; }
V9 operator++(V9 &a, int) { a.k++; return a; }
int go9() { return f9(V9{1}); }
struct V10 { int k; };
V10 operator++(V10 &a, int) { a.k++; return a; }
int f10(V10 a) { a++; return a.k; }
int go10() { return f10(V10{1}); }
struct V11 { int k; };
V11 &operator++(V11 &a);
int f11(V11 a) { ++a; return a.k; }
V11 &operator++(V11 &a) { a.k++; return a; }
int go11() { return f11(V11{1}); }
struct V12 { int k; }; enum class E12 { e1, e2 }; union U12 { int a; float b; }; namespace n12 { struct W12 { int k; }; W12 operator--(W12 &a, int) { W12 b = a; a.k--; return b; } W12 &operator--(W12 &a) { a.k--; return a; } }
V12 operator++(V12 &a, int) { V12 b = a; a.k++; return b; } V12 &operator++(V12 &a) { a.k++; return a; } E12 operator++(E12 &a, int) { E12 b = a; a = E12::e2; return b; } E12 &operator--(E12 &a) { a = E12::e1; return a; }
U12 operator++(U12 &a, int) { a.a++; return a; } int operator~(V12 a) { return ~a.k; } int operator!(V12 a) { return a.k == 2; } V12 *operator&(V12 a) { return nullptr; } int operator*(V12 a) { return a.k * 10; } int operator-(V12 a) { return -a.k; } int operator+(V12 a) { return a.k; }
int go12() { V12 v{1}; V12 w = v++; ++v; E12 e = E12::e1; E12 f = e++; int r = w.k + v.k * 10 + (int)f * 100 + (int)e * 1000; --e; U12 u{3}; u++; n12::W12 x{5}; n12::W12 y = x--; --x; V12 z{2}; return (r + u.a + y.k + x.k + (int)e + ~z + !z + *z + -z + +z) % 251; }
struct V13 { int k; }; struct S13 { V13 v; V13 a[2]; V13 *p; };
V13 operator++(V13 &a, int) { V13 b = a; a.k++; return b; } V13 &operator++(V13 &a) { a.k++; return a; }
template <class T> T step13(T t) { t++; ++t; return t; }
int go13() { S13 s{{1}, {{2}, {3}}, nullptr}; s.v++; s.a[1]++; s.p = &s.v; (*s.p)++; ++*s.p; ++s.a[0]; auto l = [&] { s.v++; return s.v.k; }; for (int i = 0; i < 2; i++) s.v++; return s.v.k * 10 + s.a[1].k + s.a[0].k + step13(V13{4}).k + l(); }
void f114(int) { } void f114(char) { }
enum class F14 { f114 = 3, f2 };
int go14() { F14 g = F14::f114; return (int)g; }
void f115(int) { } void f115(char) { }
enum class F15 { f115 = 3, f2 };
int h15(F15 f) { return (int)f; }
int go15() { F15 g; g = F15::f115; const F15 c = F15::f115; switch (g) { case F15::f115: return h15(F15::f115) + (c == F15::f115) + (int)F15::f115; default: return 0; } }
void f116(int) { } void f116(char) { }
struct S16 { enum E16 { f116 = 4 }; static const int k = 2; static void m(int) { } static void m(char) { } enum class G16 { m = 5 }; };
int go16() { S16::E16 e = S16::f116; S16::G16 g = S16::G16::m; return e + (int)g; }
namespace n17 { void f1(int) { } void f1(char) { } enum class F17 { f1 = 3 }; F17 u() { return F17::f1; } }
int go17() { return (int)n17::u() + (int)n17::F17::f1; }
void f118(int) { } enum class F18 { f118 = 3 };
int go18() { F18 g = F18::f118; return (int)g; }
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
}
