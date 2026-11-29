struct S { int m = 1; static int f() { auto k = [*this]() { return 1; }; return k(); } };
int main() { return S::f(); }
