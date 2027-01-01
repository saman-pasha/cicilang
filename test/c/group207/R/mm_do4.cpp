struct A { int g(int k = 4); int h(int a, int b); };
int A::g(int k = 4) { return k; }
int A::h(int a, int b = 2) { return a * b; }
int main() { A a; return a.g() + a.h(1); }
