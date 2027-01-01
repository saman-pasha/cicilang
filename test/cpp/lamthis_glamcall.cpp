struct S { int m = 1; int g() { return m; } int f() { auto l = [](auto x) { return x + g(); }; return l(2); } };
int main() { S s; return s.f(); }
