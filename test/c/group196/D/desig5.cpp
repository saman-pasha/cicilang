struct S { int alpha; int f() { return 1; } int beta; }; struct D : S { int g; }; class K { int p; public: K(int); }; struct N { S s; int t; };
S s1 = { .alpho = 1 };
S s2 = { .beta = 1, .gamma = 2 };
N n1 = { .s = { .bete = 1 }, .t = 2 };
N n2 = { { 1, 2 }, .x = 2 };
S sa[2] = { { .alpha = 1 }, { .zeta = 3 } };
int f(S s); int h() { return f({ .alpha = 1 }) + f(S{ .beta = 2 }) + f(S{ .bta = 2 }); }
template <class T> struct V { T a; int b; }; V<int> v = { .a = 1 };
template <class T> int tt() { V<T> w = { .a = T(), .b = 2 }; T x[2] = { [1] = 3 }; return w.b + x[1]; }
int main() { return tt<int>(); }
