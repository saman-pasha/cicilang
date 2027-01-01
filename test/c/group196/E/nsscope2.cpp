extern "C" int printf(const char *, ...);
int v = 3; int f(int) { return 1; } struct T { int k = 1; }; enum { K = 5 };
namespace o { int v = 1; int f(int) { return 2; } struct T { char k[9]; }; enum { K = 6 }; int m1() { using ::v; return v; } int m2() { using ::f; return f(1); } int m3() { using ::T; return sizeof(T); } int m4() { using ::K; return K; }
 int m5() { int r = f(1); { using ::f; r = r * 10 + f(1); } return r * 10 + f(1); } namespace p { int v = 4; int f(int) { return 7; } } int m6() { using p::f; return f(1); } int m7() { using namespace p; return p::v; } struct S { int f(int) { return 9; } int g() { using p::f; return f(1); } }; }
namespace q { using ::v; int g() { return v; } } namespace r { int v = 8; namespace s { using ::v; int g() { return v; } } }
int main() { printf("%d %d %d %d %d %d %d %d %d %d\n", o::m1(), o::m2(), o::m3(), o::m4(), o::m5(), o::m6(), o::m7(), o::S().g(), q::g(), r::s::g()); }
