// A CLASS'S OWN MEMBER HIDES A BASE'S OF ITS NAME (1.6.214; [class.member.lookup]/3), a constant, an object or a function over a
// base's enumerator or constant: `C::N' was the base's enumerator with no word
extern "C" int printf(const char *, ...);
struct A1 { enum { N1 = 3 }; }; struct C1 : A1 { static constexpr int N1 = 4; };
int run1() { printf("%d\n", C1::N1); return 0; }
struct A2 { enum { N2 = 3 }; }; struct C2 : A2 { static const int N2 = 4; int g() { return N2 + C2::N2; } };
int run2() { printf("%d %d\n", C2::N2, C2().g()); return 0; }
struct A3 { enum { N3 = 3 }; }; struct C3 : A3 { int N3 = 4; int g() { return N3 + C3::N3 + A3::N3; } };
int run3() { C3 c; printf("%d %d %d\n", c.N3, c.g(), c.A3::N3); return 0; }
struct A4 { enum { N4 = 3 }; }; struct C4 : A4 { enum { N4 = 4 }; int g() { return N4 + C4::N4 + A4::N4; } };
int run4() { C4 c; printf("%d %d %d\n", c.N4, c.g(), C4::N4); return 0; }
struct A5 { static constexpr int N5 = 3; }; struct C5 : A5 { enum { N5 = 4 }; int g() { return N5 + C5::N5 + A5::N5; } };
int run5() { C5 c; printf("%d %d %d\n", c.N5, c.g(), C5::N5); return 0; }
template <class T6> struct A6 { enum { N6 = 3 }; }; template <class T6> struct C6 : A6<T6> { static constexpr int N6 = 4; int g() { return N6 + C6::N6 + A6<T6>::N6; } };
int run6() { C6<int> c; printf("%d %d\n", c.g(), C6<int>::N6); return 0; }
struct A7 { enum { N7 = 3 }; }; struct C7 : A7 { static int N7; int g() { return N7 + C7::N7 + A7::N7; } }; int C7::N7 = 6;
int run7() { C7::N7++; printf("%d %d\n", C7::N7, C7().g()); return 0; }
struct A8 { enum { N8 = 3 }; }; struct C8 : A8 { static int N8() { return 8; } int g() { return N8() + C8::N8() + A8::N8; } };
int run8() { printf("%d %d\n", C8::N8(), C8().g()); return 0; }
int main() { return run1() | run2() | run3() | run4() | run5() | run6() | run7() | run8(); }
