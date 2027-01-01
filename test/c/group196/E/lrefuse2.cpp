// a member function's object is a use of an enclosing local, a constexpr one's too: a local class's, a lambda's and an enumerator's (1.6.219)
struct V { int n; explicit constexpr V(int i) : n(i) {} constexpr V twice() const { return V(n * 2); } constexpr int get() const { return n; } };
struct W { V in; constexpr W(int i) : in(i) {} };
struct A { int n; int m[2]; constexpr int get() const { return n; } constexpr int operator[](int i) const { return m[i]; } };
int f1() { constexpr V v1(3); struct L { char c[v1.n]; int q = v1.n; }; return sizeof(L); }
int f2(int p2) { int v2 = 1; struct L { int g() { return v2; } int h() { int z = 2; return z + p2; } }; return L().g(); }
int f3() { constexpr V v3(3); struct L { int g() { return v3.get(); } }; return L().g(); }
int f4() { constexpr W w4(3); struct L { int g() { return w4.in.get(); } }; return L().g(); }
int f5() { constexpr W w5(3); struct L { int g() { return w5.in.n; } }; return L().g(); }
int f6() { constexpr V v6(3); auto l = [] { return v6.get(); }; return l(); }
int f7() { constexpr V v7(3); auto l = [] { return v7.n; }; return l(); }
int f8() { constexpr A v8{1, {2, 3}}; struct L { int g() { return v8.get(); } int h() { return v8.n + v8.m[1]; } }; return L().g(); }
int f9() { constexpr A v9{1, {2, 3}}; auto l = [] { return v9[1]; }; return l(); }
int fa() { constexpr A va{1, {2, 3}}; auto l = [] { return va.m[1]; }; return l(); }
int fb() { constexpr V vb(3); enum { Ba = vb.n, Bb = vb.twice().n }; return Ba; }
struct M { int k; int fc() { int vc = 1; struct L { int k = vc; L() : k(vc) { k += vc; } }; return L().k; } };
namespace n { template <class T> int fd(T vd) { return vd; } int fe(int ve) { struct L { static int g() { return ve; } }; return L::g(); } }
auto ff() { int vf = 1; auto l = [&] { int vg = 2; struct L { int g() { return vg; } }; return L().g() + vf; }; return l(); }
