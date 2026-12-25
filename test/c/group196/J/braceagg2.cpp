// an aggregate and a class made of braces, in parentheses too (1.6.214)
struct B { int c, d; }; struct D1 { int c; int e = 4; }; struct K { int a; K(int x, int y) : a(x + y) { } }; struct L1 { B b; int z; };
B f7() { return B({1, 2}); }
D1 f8() { return D1({1}); }
K f9() { return K({1, 2}); }
int main() { B b({3, 4}); L1 l({{1, 2}, 5}); L1 m = L1({{1, 2}, 6}); return f7().d - 2 + f8().e - 4 + f9().a - 3 + b.d - 4 + l.z - 5 + m.z - 6; }
