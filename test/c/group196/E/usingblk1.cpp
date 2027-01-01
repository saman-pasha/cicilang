extern "C" int printf(const char *, ...);
namespace o { int z = 2, y = 3, p = 4; int f(int) { return 5; } struct T { int v = 6; }; enum { K = 7 }; } int z = 10, y = 20; int f(int) { return 50; } namespace o2 { int f(double) { return 8; } }
int a1() { using namespace ::o; int z = 100; return z; }
int a2(int p) { using namespace o; return p; }
int a3() { int s = 0; int p = 200; { using namespace o; s += p; } for (int p = 0; p < 2; p++) { using namespace o; s += p; } auto l = [&](int K) { using namespace o; return K + p; }; return s + l(1); }
int a4() { using o::z; { int z = 300; { using namespace o; return z; } } }
int a5() { int T = 1; { using namespace o; struct T { int v = 60; } t; return t.v; } }
int a7() { struct T { int v = 9; }; { using namespace o; return T().v; } }
struct S { int p = 11; int m() { using namespace o; return p; } int n() { using o::p; return p; } };
namespace n { namespace m { int h(int x) { return x * 3; } int k = 9; } int h(int x) { return x * 2; } int k = 4; } 
int h5() { using n::h; using n::k; int a = 0; { using namespace n::m; a = h(1) * 10 + k; } int z = 5; { using namespace o; a += z; } return a; }
int main() { printf("%d\n", h5()); printf("%d %d %d %d %d %d %d %d\n", a1(), a2(400), a3(), a4(), a5(), a7(), S().m(), S().n()); }
