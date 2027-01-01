struct S { int m = 1; int f() { auto o = [] { return (int)sizeof([this] { return m; }); }; return o(); } };
int main() { S s; return s.f() - 8; }
