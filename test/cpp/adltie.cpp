namespace N { struct A {}; int g(A) { return 1; } }
int g(N::A &) { return 2; }
int main() { N::A a; return g(a); }
