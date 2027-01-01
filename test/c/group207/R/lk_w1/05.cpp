struct S { S(int); friend int f(const S &) { return 1; } };
int main() { S s(1); int (*p)(const S &) = f; return p(s); }
