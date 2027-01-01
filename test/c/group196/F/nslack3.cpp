extern "C" int printf(const char *, ...);
int f(int) { return 1; } int f(double) { return 2; } int v = 3; struct K { int a = 4; }; typedef int I; enum E { EA = 6 }; template <class T> T t(T a) { return a; }
namespace a { int f(int) { return 10; } int g(int) { return 11; } inline namespace v1 { int h(int) { return 12; } int w = 13; } int only1 = 30; namespace { int x = 14; int y(int) { return 15; } } }
namespace u { using namespace a; int k = 20; } namespace us { using ::f; using ::v; using ::K; using a::g; int z = 21; } namespace al = a; namespace o { namespace a { int q = 22; } int r = a::q + ::a::w; int e(int) { return ::f(1); } }
namespace dd { struct S { int m; friend int fr(S) { return 23; } }; union U { int i; }; enum { A1 = 24 }; enum class C { X = 25 }; extern int ex; template <class T> struct B { T b; }; template <class T> T tt(T a) { return a + 1; } int vt[2] = { 26, 27 }, *pt = vt; typedef struct { int i; } An; using Al = int; }
int dd::ex = 28; namespace dd { int late(int) { return 29; } }
int h(int) { return 90; } int w = 91; int x = 92; int y(int) { return 93; } int g(int) { return 94; } int q = 95; int ex = 96; struct S { }; struct U { }; int A1 = 97; int late(int) { return 98; } int late(long) { return 99; } template <class T> T tt(T) { return 100; } struct B { }; int pt = 101; typedef long An; typedef long Al;
int main() {
  printf("%d %d %d %d %d %d %d\n", a::f(1), a::h(1), a::v1::h(1), a::w, a::x, a::y(1), al::f(2)); printf("%d %d %d %d %d %d\n", u::only1, u::f(1), u::g(1), u::h(1), u::w, u::x);
  us::K k; printf("%d %d %d %d %d %d\n", us::f(1), us::f(1.5), us::v, us::g(1), k.a, us::z); printf("%d %d %d %d\n", o::r, o::a::q, o::e(1), ::a::h(3));
  dd::S s = { 1 }; dd::U un = { 2 }; dd::B<int> b = { 3 }; dd::An an = { 4 }; dd::Al al2 = 5; printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", dd::A1, (int)dd::C::X, dd::ex, dd::late(1), dd::tt(1), dd::vt[1], *dd::pt, s.m, un.i, b.b, an.i, al2, fr(s)); printf("%d %d %d %d\n", ::EA, ::v, ::t(5), ::I(3)); }
