struct A { A(); int x; };
A::A() : x(later()) {}
int later() { return 1; }
int main() { A a; return a.x - 1; }
