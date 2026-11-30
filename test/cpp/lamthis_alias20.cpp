struct S { int m = 1; int f() { auto o = [] { using T = decltype([=] { return m; }); return (int)sizeof(T); }; return o(); } };
int main() { S s; return s.f() - 1; }
