struct B { int x; int gx() { return x; } }; struct Tr : B { int v = 7, w; }; struct T2 { B b; int k[2]; }; struct T3 { int k; int s() { return k; } };
struct H { Tr t; H(int k) : t{{1}} {} }; struct H2 { T2 t; H2(int k) : t{{k}} {} }; struct H3 { T2 t; H3(B b) : t{b} {} }; struct H4 { T3 t; H4(int b) : t({b}) {} }; struct H5 { T3 t; H5(int b) : t{T3{b}} {} };
int main() { return H(1).t.x + H2(3).t.b.x * 10 + H3(B{3}).t.b.x + H4(1).t.k + H5(1).t.k; }
