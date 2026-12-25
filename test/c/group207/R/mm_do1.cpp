struct A { int g(int k); int h(); };
int A::g(int k = 4) { return k; }
int A::h() { return g(); }
int main() { A a; return a.h() - 4; }
