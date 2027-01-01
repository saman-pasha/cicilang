/* cicilang 1.6.214: ... a temporary's, and the copies, the empty braces and the aggregates that build */
struct B { int a; private: int b; }; struct A : private B { int k; }; struct Pub { int a, b; }; struct Der : Pub { int c; };
class C { public: C() = default; int a, b; };
int f(B); int g(Pub p) { return p.a; }
int h() { f(B{1, 2}); B b0{}; B b1{b0}; B b2 = {b0}; B b3 = b0; g({1, 2}); g(Pub{3}); Der d{{1, 2}, 3}; auto x = Pub{4, 5}; return d.c + x.a + (&b1 == &b2) + (&b3 == nullptr); }
template<class T> T mk() { return T{1, 2}; }
int k() { return mk<Pub>().a; }
struct Fr { friend int m(); private: int q; }; int m() { Fr fr{1}; return 0; }
struct Bits { int a : 3; private: int b : 4; }; Bits bb = {1, 2};
struct St { static int s; int a; private: static int t; }; St st{1};
