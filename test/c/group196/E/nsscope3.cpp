extern "C" int printf(const char *, ...);
int v = 3; int f(int) { return 30; } struct T { int k = 5; };
namespace n { int v = 1; int f(int) { return 10; } struct T { char k[2]; };
 struct B { int v = 7; int f(int) { return 70; } }; struct D : B { int m() { return v; } int g() { return f(1); } };
 template <class X> struct TB { int v = 8; }; struct E : TB<int> { int m() { return v; } }; template <class X> struct G : TB<X> { int m() { return v; } int h() { return this->v; } };
 int a1() { int a = v; { int v = 6; a = a * 10 + v; } return a * 10 + v; } int a2() { int r = f(1); { int f = 2; r += f; } return r + f(1); }
 int a3(int x) { if (int v = x) return v; return v; } int a4() { int s = 0; for (int v = 0; v < 3; ++v) s += v; return s * 10 + v; } int a5() { int w = sizeof(T); { struct T { char z[4]; }; w = w * 10 + sizeof(T); } return w * 10 + sizeof(T); }
 int a6() { auto l = [](int v) { return v; }; return l(4) * 10 + v; }
 struct S { int q; S() : q(v) { int v = 9; q = q * 10 + v; } S(int v) : q(v) {} ~S() { { int v = 2; q = v; } q = v; } int z() { int r = v; int v = 5; return r * 10 + v; } };
 struct M { static int v; int m() { return v; } }; int M::v = 44; int k1() { return v; } int k2() { static int s = v; int v = 4; return s * 10 + v; } int k3() { int v = 1, w = v + 1; return w * 10 + v; } int k4() { try { throw 5; } catch (int v) { return v * 10 + n::v; } } }
int main() { using namespace n; n::S s; printf("%d %d | %d %d %d | %d %d %d %d | %d %d %d | %d %d %d | %d %d %d %d %d\n", n::D().m(), n::D().g(), n::E().m(), n::G<int>().m(), n::G<int>().h(), a1(), a2(), a3(0), a3(2), a4(), a5(), a6(), s.q, n::S(3).q, s.z(), n::M().m(), k1(), k2(), k3(), k4()); }
