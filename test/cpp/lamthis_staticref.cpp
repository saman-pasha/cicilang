struct S { int m = 1; static int f() { auto l = []() { auto k = [&]() { return m; }; return k(); }; return l(); } };
int main() { return S::f(); }
