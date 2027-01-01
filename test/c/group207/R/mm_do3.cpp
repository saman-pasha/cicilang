struct A { int v; A(int k, int j); };
A::A(int k, int j = 3) : v(k + j) {}
namespace q { struct B { int f(int); }; }
int q::B::f(int k = 2) { return k; }
int main() { A a(1); A b(1, 1); q::B c; return a.v + b.v + c.f() - 8; }
