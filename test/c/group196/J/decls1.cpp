// what a declaration of the program's may not say: each form was built with no word
struct S { int a; }; typedef int T1; namespace N1 { int f(); } struct I;
struct C1 { C1() : x(1), x(2) { } int x; };
struct C2 { virtual int f(); virtual S *g(); };
struct D2 : C2 { float f(); int *g(); };
struct C3 : S, S { };
struct C4 { friend nosuch; friend class Z; };
struct C5 { int operator+(int, int); bool operator!(int); };
int operator+(int, int);
int operator/(S);
struct C6 { int f(int a = nosuch); };
int f1(int a = 1, int b);
struct C7 { using T1::x; };
enum class E2 : float { A };
using nosuch;
namespace N9 = nosuch;
struct C8 { ~D(); };
struct C9 { C9(C9 c); };
