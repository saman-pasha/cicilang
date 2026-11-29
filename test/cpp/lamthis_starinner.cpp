struct S { int m = 1; int f() { auto l = []() { auto k = [*this]() { return m; }; return k(); }; return l(); } };
int main() { S s; return s.f(); }
