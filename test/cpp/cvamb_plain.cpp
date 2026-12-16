struct A { int f() const { return 1; } int f() volatile { return 2; } };
int main() { A a; return a.f(); }
