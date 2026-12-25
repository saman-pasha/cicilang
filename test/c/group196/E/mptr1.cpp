struct S { int a, b; int f(int x) { return x; } }; S gs; int S::*const q = &S::b; int (S::*const qf)(int) = &S::f; struct H { int S::*const m = &S::a; }; int g1;
int main() { q = &S::a;
 qf = nullptr;
 int S::*const l = q; l = q;
 H h; h.m = q; constexpr int S::*c = &S::b;
 c = q; return gs.*q; }
