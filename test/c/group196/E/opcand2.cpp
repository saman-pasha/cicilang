struct A { int v; }; struct B { int v; }; struct C { int v; int operator+(int) const { return v; } }; using CC = C; enum E { e1 };
int operator+(A a, A b) { return a.v + b.v; }
int operator+(A a, int b);
int operator+(const A &a, A *b);
int operator<<(A a, int b) { return a.v; }
int operator==(A &a, A &b) { return 1; }
int f(B b) { return b + b; }
int g(B b, A a) { return a + b; }
int h(B b, A a) { return a << b; }
int i(const A a, A b) { return a == b; }
int k(B b, A a) { return (a + 1) + (b - a); }
namespace n { struct K {}; int operator-(K, K) { return 0; } int m(B b) { return b - b; } } 
int o(B b) { return b - b; }
