struct A { operator int() const { return 1; } operator const char *() const { return "A"; } }; struct D : A {}; struct B { B(const A &) {} };
struct C { operator int() const { return 2; } }; struct E { operator char() { return 'c'; } operator B(); }; enum En { e0 }; struct F { operator En() const { return e0; } };
int f(int) { return 1; } int f(const char *) { return 2; } int g(long) { return 3; } int g(B) { return 4; } int h(int) { return 5; } int h(double) { return 6; } int k(const int &) { return 7; } int k(void *) { return 8; }
struct M { int m(int) { return 1; } int m(const char *) { return 2; } M(int) {} M(const char *) {} int operator+(int) { return 9; } int operator+(const char *) { return 8; } };
int q(int, int) { return 1; } int q(const char *, long) { return 2; } int ok(int) { return 1; } int ok(...) { return 2; } int o2(const A &) { return 3; } int o2(int) { return 4; } int o3(A) { return 5; } int o3(const char *) { return 6; } int o4(En) { return 7; } int o4(int) { return 8; }
int main() { A a; D d; C c; E e; F x; int s = 0;
 s += f(a);
 s += f(d);
 s += g(c);
 s += h(c);
 s += h(a);
 s += k(a);
 s += M(3).m(a);
 M mm(a);
 s += M(3) + d;
 s += q(a, 1);
 s += g(e);
 s += g(d);
 s += ok(a) + o2(a) + o2(d) + o3(d) + o4(x) + o4(c) + f(c);
 return s; }
