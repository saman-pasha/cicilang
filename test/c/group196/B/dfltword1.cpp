// a default argument's words at the parameter, once, and none at a call that takes it (1.6.214)
int h(int k = 1 << 33);
int h2(signed char k = 300) { return k; }
struct S { int m(int k = 1 << 34); S(signed char c = 301); };
int S::m(int k) { return k; }
template <class T> int tt(T t, int k = 1 << 35);
int h3(float f = 16777217, int z = (1, 2));
void f() { extern int loc(int k = 1 << 36); }
int use() { extern S gs; h(); h3(); tt(1); return gs.m() + h2(); }
