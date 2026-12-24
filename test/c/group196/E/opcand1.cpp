struct A { int v; }; struct B { int v; };
int operator+(A a, A b) { return a.v + b.v; }
int operator-(A a) { return a.v; }
int f(B b) { return b + b; }
int g(B b) { return b + 1; }
int h(B b) { return -b; }
int i(B b, A a) { return a + b; }
