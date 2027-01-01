// A CLASS TEMPLATE'S CONST MEMBER OF ITS PARAMETER'S TYPE (1.6.83)
struct S { int v; int f() { return 1; } };
template <class X> struct W { const X x; };
int main() { W<S> w{{5}}; return w.x.f(); }
