struct A { int g(int k); };
int A::g(int k = 4) { return k; }
int main() { A a; return a.g(); }
