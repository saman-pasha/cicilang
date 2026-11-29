struct S { int m = 1; static int f() { auto k = [&]() { return m; }; return k(); } };
int main() { return S::f(); }
