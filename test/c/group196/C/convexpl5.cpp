struct S { int k; explicit operator int() const { return k; } };
struct R { int k; operator int() const { return k; } };
struct P { int *p; explicit operator int *() const { return p; } };
struct A { int a[2]; };
int g(S{1});
long h(S{1});
long h2(R{1});
char h3{R{1}};
int f1(S s) { return s; }
int f2(S s) { switch (s) { case 1: return 1; } return 0; }
int f3(int);
int f4(S s) { return f3(s); }
int f5(S s) { int a[2] = {s, 1}; return a[0]; }
int f6(S s) { int i; i = s; return i; }
int f7(P p) { const void *q(p); return !q; }
bool f8(S s) { return static_cast<bool>(s); }
int f9(S s) { if (s) return 1; return 2; }
int f10(S s) { return s + 1; }
char f11(S s) { return static_cast<char>(s); }
A f12(S s) { return A{{s}}; }
int f13(S s) { static long k(s); return k; }
