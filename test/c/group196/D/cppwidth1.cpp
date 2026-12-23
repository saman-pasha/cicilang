// a bit-field's width that is no constant, with clang++'s note of why, and one past its type (1.6.196; [class.bit]/1)
int n = 3; double d = 2; volatile const int vc = 3; constexpr int cf(int x) { return x + 1; }
#define CX constexpr
static CX int mf(int x) { return x; } static_assert(mf(2) == 2); enum { MZ = mf(3) };
const int cw = 6; const int cfw = cf(2); const int bad = n;
struct B { int b : sizeof(int); };
struct C { int b : cw; int c : cfw; int d : cf(3); int e : sizeof(n) * 4; static const int k = 3; int g : k; enum { Z = 4 }; int z : Z; int m : mf(2); };
struct H { static const int n = 5; }; struct H2 : H { int b : n; };
struct A0 { int a : n; int c; };
struct A1 { int a : d; };
struct A2 { int a : bad; };
struct A5 { int a : vc; };
struct A6 { int a : n + 1; int b : 3; };
struct A7 { int a : 5 / (cw - 6); };
struct A8 { int a : undecl; };
struct W { int a : 40; char b : 12; unsigned c : 33, e : 5; bool f : 8; };
template <int N> struct D { int d : N; int e : N + 1; int n : 2; };
D<4> d4;
template <class T> struct TT { T v : sizeof(T) * 2; };
TT<int> tt;
int main() { return 0; }
