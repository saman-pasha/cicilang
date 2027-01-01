struct P1 { private: int u; int v; int w = 3; int get() { return v; } public: P1(int x) : u(x), v(x) {} void k(); };
struct P2 { private: int u; void nd(); }; class P3 { int a, b; friend int fr(P3 &); }; int fr(P3 &p) { return p.a; }
class P4 { int a; char *s; P1 z; }; class P5 { int a; public: P5() : a(3) {} }; class P6 { int a[3]; P5 q; static int st; }; 
class P7 { int x; [[maybe_unused]] int y; struct In { int f; }; In i; friend class P8; }; union U1 { private: int g; };
template <class T> class TP { int unused; }; TP<int> tp;
void P1::k() {} static int sfn(); static inline int sin1() { return 1; } static const int cc = 3; const int c2 = 4; static int vv = 2; namespace { struct An { void m() {} int f() { return 1; } }; int g3(); }
int main() { typedef int T1; return 0; }
