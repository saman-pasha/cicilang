struct A { virtual void f() = 0; };
struct S { void m(A a) {} };
int main() { return 0; }
