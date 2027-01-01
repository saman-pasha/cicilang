struct A { A(int); void m(int a); int g(); static int s(int); int o(int, int = 2); };
int A::s(int k) { return k; }
A::A(int v) { }
void A::m(int b) { }
int A::o(int p, int q) { return p; }
int A::g() { return 1; }
void f(const A &c) { A a; A b(1, 2); a.m(); a.g(1); A::s(); a.o(); c.g(); a.m("x"); }
