struct S { int m = 1; int g() { return m; } int f() { auto l = [this]() { auto k = []() { return g(); }; return k(); }; return l(); } };
int main() { S s; return s.f(); }
