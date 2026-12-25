// a class declared alone, wherever C++ asks it complete (1.6.214)
struct I;
I a1[3];
int f1() { I b[2]; return 0; }
int f2() { try { } catch (I &) { } return 0; }
int f3() { try { } catch (I e) { } return 0; }
int f4() { try { } catch (I *) { } return 0; }
int f5(I *p) { throw *p; }
int f6(I *p) { throw p; }
int f7(I &a) { I(); return 0; }
int g1(I &a) { I b(a); return 0; }
int g2() { static_cast<I>(1); return 0; }
int g3() { return I::z; }
int g4() { I::m(); return 0; }
int g5(I &a) { return a + 1; }
struct D { I *p; int k() { return p->z; } };
struct H { virtual I v() = 0; I w(); };
int g7(H *h) { h->w(); return 0; }
int g8(I &a) { return alignof(I); }
template<class T> int tt(T *p) { return p->x; }
int g9(I *a) { return tt(a); }
int hh(I *a) { return !a; }
