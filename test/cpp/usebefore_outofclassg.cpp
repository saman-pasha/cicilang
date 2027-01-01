struct A { int f(); };
int A::f() { return g(); }
int g() { return 1; }
int main() { A a; return a.f() - 1; }
