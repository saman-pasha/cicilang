struct S { int m = 1; static int f() { auto l = []() { auto k = [this]() { return 1; }; return k(); }; return l(); } };
int main() { return S::f(); }
