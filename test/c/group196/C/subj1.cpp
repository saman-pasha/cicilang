#define A __attribute__((cold))
#define P __attribute__((packed))
template <class T, typename U = int> struct S { int m A; static int sm __attribute__((noinline)); A T u; U u2 A; T f(T) P; S() P; ~S() P; static T s2 A; };
struct Q { explicit Q(int) P; Q(const Q &) P = default; virtual int v(int) const P; virtual int w() P = 0; int operator()(int) P { return 1; } operator bool() const P { return true; } friend int fr(int) P; P int g() const noexcept { return 1; } P virtual void h(); int (*fp)(int) P; P static int k(int a P); static constexpr int c1 A = 1; inline static int c2 A = 2; mutable int mu A; A Q(char); int f3(int) A; };
struct A2 final { int a; } A; class A B2 final { }; struct C { int a; } A c1; struct D { int a; } __attribute__((noinline)) t, *u; struct E { int a; } __attribute__((regparm(1))) w A; enum En { X } A e; A struct G { int a; } gg, *hh; P struct H { char c; int a; } h1; A static struct I { int a; } i1; A enum J { Y } j1;
void fn() { struct L { int a; } A l1; A struct M { int a; } m1; A int l2(3); int l3(3), l4 A; }
A int w1(int(3)); int w2(3), w3 A; A int w4{3}; int (w5) A; A int (w6); A int w7(int(a));
