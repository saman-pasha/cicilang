struct A { int a; A(int x) : a(x) {} A(int x, int y) : a(x * y) {} }; struct M { int m = 7; }; struct C { int c; C(const char *) : c(9) {} C() : c(1) {} };
struct D : A, M { using A::A; }; struct E : M, A { using A::A; int e = 5; }; struct F : A, C { using A::A; using C::C; F() : A(0) {} }; 
int main() { D d(3); D d2(2, 5); E e(4); F f(6); F g; return d.a + d.m + d2.a + e.a + e.m + e.e + f.a + f.c + g.c + g.a - 44; }
