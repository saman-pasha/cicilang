struct A { static int g(int k); };
int A::g(int k = 4) { return k; }
int main() { return A::g() - 4; }
