#ifdef _GNU_SOURCE
#error gnu
#endif
struct A { virtual int f() { return 1; } virtual ~A() {} int x; }; struct B : A { int f() override { return x; } };
int g(A *a) { try { if (a->f() > 3) throw 5; } catch (int e) { return e; } return dynamic_cast<B *>(a) != nullptr; }
inline int cnt() { static int n = 0; return ++n; } int h() { B b; b.x = cnt(); return g(&b); }
thread_local int tl = 3; int t() { return tl++; }
