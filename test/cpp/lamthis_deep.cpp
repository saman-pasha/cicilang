struct S { int m = 1; int f() { auto a = [this]() { auto b = [this]() { auto c = []() { return m; }; return c(); }; return b(); }; return a(); } };
int main() { S s; return s.f(); }
