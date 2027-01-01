// A NAME OF ONE KIND AT FILE SCOPE AND OF ANOTHER IN A CLASS (1.6.214; [basic.scope.hiding], [basic.lookup.qual]): the class's own is
// the bare name in its members, `::N' the file's; a base's, an enclosing class's and a namespace's beside them. `::N' was the class's
// own constant or enumerator with no word, and a class beside a function, a type or a class template of its name was refused
extern "C" int printf(const char *, ...);
// cls fn file/class
struct N1 { int a; };
struct C1 { static int N1(int k) { return k; } int g() { return N1(4) * 10 + ({ ::N1 x = { 3 }; x.a; }); } };
int run1() { printf("%d %d %d\n", C1().g(), ({ N1 x = { 3 }; x.a; }), C1::N1(4)); return 0; }
// cls td file/class
struct N2 { int a; };
struct C2 { typedef int N2; int g() { return ({ N2 x = 4; x; }) * 10 + ({ ::N2 x = { 3 }; x.a; }); } };
int run2() { printf("%d %d %d\n", C2().g(), ({ N2 x = { 3 }; x.a; }), ({ C2::N2 x = 4; x; })); return 0; }
// cls ec file/class
struct N3 { int a; };
struct C3 { enum class N3 { e = 4 }; int g() { return (int)N3::e * 10 + ({ ::N3 x = { 3 }; x.a; }); } };
int run3() { printf("%d %d %d\n", C3().g(), ({ N3 x = { 3 }; x.a; }), (int)C3::N3::e); return 0; }
// var fn file/class
static int N4 = 3;
struct C4 { static int N4(int k) { return k; } int g() { return N4(4) * 10 + (::N4 + 0); } };
int run4() { printf("%d %d %d\n", C4().g(), (N4 + 0), C4::N4(4)); return 0; }
// var var file/class
static int N5 = 3;
struct C5 { static constexpr int N5 = 4; int g() { return (N5 + 0) * 10 + (::N5 + 0); } };
int run5() { printf("%d %d %d\n", C5().g(), (N5 + 0), (C5::N5 + 0)); return 0; }
// var enr file/class
static int N6 = 3;
struct C6 { enum { N6 = 4 }; int g() { return (int)N6 * 10 + (::N6 + 0); } };
int run6() { printf("%d %d %d\n", C6().g(), (N6 + 0), (int)C6::N6); return 0; }
// var tf file/class
static int N7 = 3;
struct C7 { template <class T7> static int N7(T7 k) { return k; } int g() { return N7<int>(4) * 10 + (::N7 + 0); } };
int run7() { printf("%d %d %d\n", C7().g(), (N7 + 0), C7::N7<int>(4)); return 0; }
// td cls file/class
typedef int N8;
struct C8 { struct N8 { int a; }; int g() { return ({ N8 x = { 4 }; x.a; }) * 10 + ({ ::N8 x = 3; x; }); } };
int run8() { printf("%d %d %d\n", C8().g(), ({ N8 x = 3; x; }), ({ C8::N8 x = { 4 }; x.a; })); return 0; }
// td ec file/class
typedef int N9;
struct C9 { enum class N9 { e = 4 }; int g() { return (int)N9::e * 10 + ({ ::N9 x = 3; x; }); } };
int run9() { printf("%d %d %d\n", C9().g(), ({ N9 x = 3; x; }), (int)C9::N9::e); return 0; }
// tc fn file/class
template <class T10> struct N10 { T10 a; };
struct C10 { static int N10(int k) { return k; } int g() { return N10(4) * 10 + ({ ::N10<int> x = { 3 }; x.a; }); } };
int run10() { printf("%d %d %d\n", C10().g(), ({ N10<int> x = { 3 }; x.a; }), C10::N10(4)); return 0; }
// tc td file/class
template <class T11> struct N11 { T11 a; };
struct C11 { typedef int N11; int g() { return ({ N11 x = 4; x; }) * 10 + ({ ::N11<int> x = { 3 }; x.a; }); } };
int run11() { printf("%d %d %d\n", C11().g(), ({ N11<int> x = { 3 }; x.a; }), ({ C11::N11 x = 4; x; })); return 0; }
// tc tf file/class
template <class T12> struct N12 { T12 a; };
struct C12 { template <class T12> static int N12(T12 k) { return k; } int g() { return N12<int>(4) * 10 + ({ ::N12<int> x = { 3 }; x.a; }); } };
int run12() { printf("%d %d %d\n", C12().g(), ({ N12<int> x = { 3 }; x.a; }), C12::N12<int>(4)); return 0; }
// enr var base/derived
struct A13 { enum { N13 = 3 }; };
struct C13 : A13 { static constexpr int N13 = 4; int g() { return (N13 + 0) * 10 + (int)A13::N13; } };
int run13() { printf("%d %d %d\n", C13().g(), (int)A13::N13, (C13::N13 + 0)); return 0; }
// tc fn base/derived
struct A14 { template <class T14> struct N14 { T14 a; }; };
struct C14 : A14 { static int N14(int k) { return k; } int g() { return N14(4) * 10 + ({ A14::N14<int> x = { 3 }; x.a; }); } };
int run14() { printf("%d %d %d\n", C14().g(), ({ A14::N14<int> x = { 3 }; x.a; }), C14::N14(4)); return 0; }
// fn cls class/nested
struct A15 { static int N15(int k) { return k; } struct C15 { struct N15 { int a; }; int g() { return ({ N15 x = { 4 }; x.a; }) * 10 + A15::N15(3); } }; int h() { return N15(3); } };
int run15() { printf("%d %d %d %d\n", A15::C15().g(), A15::N15(3), ({ A15::C15::N15 x = { 4 }; x.a; }), A15().h()); return 0; }
// fn tc class/nested
struct A16 { static int N16(int k) { return k; } struct C16 { template <class T16> struct N16 { T16 a; }; int g() { return ({ N16<int> x = { 4 }; x.a; }) * 10 + A16::N16(3); } }; int h() { return N16(3); } };
int run16() { printf("%d %d %d %d\n", A16::C16().g(), A16::N16(3), ({ A16::C16::N16<int> x = { 4 }; x.a; }), A16().h()); return 0; }
// tc fn class/nested
struct A17 { template <class T17> struct N17 { T17 a; }; struct C17 { static int N17(int k) { return k; } int g() { return N17(4) * 10 + ({ A17::N17<int> x = { 3 }; x.a; }); } }; int h() { return ({ N17<int> x = { 3 }; x.a; }); } };
int run17() { printf("%d %d %d %d\n", A17::C17().g(), ({ A17::N17<int> x = { 3 }; x.a; }), A17::C17::N17(4), A17().h()); return 0; }
// cls td ns18
struct N18 { int a; };
namespace n18 { typedef int N18; int g() { return ({ N18 x = 4; x; }) * 10 + ({ ::N18 x = { 3 }; x.a; }); } }
int run18() { printf("%d %d %d\n", n18::g(), ({ N18 x = { 3 }; x.a; }), ({ n18::N18 x = 4; x; })); return 0; }
int main() { return run1() | run2() | run3() | run4() | run5() | run6() | run7() | run8() | run9() | run10() | run11() | run12() | run13() | run14() | run15() | run16() | run17() | run18(); }
