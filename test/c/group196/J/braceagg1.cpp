// an aggregate and a class made of braces, in parentheses too (1.6.214)
struct A { signed char c = 1; int d = 1; };
struct B { int c, d; };
struct C1 { B b; int e; };
int f(B b) { return b.d; }
A f5() { return A{1}; }
B f6() { return B{1}; }
B f7() { return B({1, 2}); }
int main() { B{1, 2}; int r = f(B{3, 4}) - 4 + f5().c - 1 + f6().d + C1{B{1, 2}, 3}.b.d - 2; B b = B{B{5, 6}}; const B &q = B{7, 8}; r += b.c - 5 + q.d - 8; C1 c = C1{{1, 2}, 3}; r += c.b.c - 1; B a[] = { B{1, 2}, B{3} }; return r + a[1].c - 3 + a[1].d + f7().c - 1; }
