struct S { int m = 1; int f() { auto o = [this]() -> decltype(auto) { auto k = [](auto x) { return x + m; }; return k(1); }; return o(); } };
int main() { S s; return s.f() - 2; }
