struct A { int f(int) const { return 1; } int f(int) volatile { return 2; } int f() const volatile { return 3; } };
int main() { A a; return a.f(1); }
