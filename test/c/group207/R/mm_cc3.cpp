struct A { int a; };
int g(int, ...);
int f(A ca) { A x = A(ca), y(A(ca)), z{A(ca)}; A w = A(A(ca)); g(1, x.a, y.a); return 0; }
