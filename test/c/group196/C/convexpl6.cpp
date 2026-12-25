struct S { int k; explicit operator int() const { return k; } };
struct R { int k; operator int() const { return k; } };
struct Q { int k; explicit operator int() const { return k; } explicit operator long() const { return k; } };
struct U { operator int() const; operator long() const; };
struct V { explicit operator int() const; operator long() const; };
enum class E { a }; struct X { explicit operator E() const { return E::a; } };
struct Y { template <class T> explicit operator T() const { return T(); } };
struct Z { struct T { int a; }; explicit operator T() const; };
int f1(R r) { int *p; p = r; return !p; }
int f2(Q q) { switch (q) { case 1: return 1; } return 0; }
int f3(U u) { switch (u) { case 1: return 1; } return 0; }
int f4(V v) { switch (v) { case 1: return 1; } return 0; }
int f6(X x) { switch (x) { case E::a: return 1; } return 0; }
int f7(Y y) { switch (y) { case 1: return 1; } return 0; }
int f8(S s, int *a) { return a[s]; }
int *f9(S s) { return new int[s]; }
int f10(S s) { while (s) return 1; return s ? 1 : 2; }
int f11(S s) { return !s; }
int f13(X x) { if (x) return 1; return 0; }
int f14(Z z) { if (z) return 1; return 0; }
int f15(Q q) { do {} while (q); for (; q;) {} return 0; }
int f16(Y y) { if (y) return 1; return 0; }
bool f17(S s) { bool b = s; return b; }
int f18(S s) { static_assert(S{1}); return 0; }
