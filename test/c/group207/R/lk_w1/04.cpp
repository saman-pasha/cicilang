namespace a { struct S { S(int); friend int f(const S &) { return 1; } }; int g(S); }
int main() { a::S s(1); return a::f(s); }
