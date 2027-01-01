struct S { S(int); friend int f(const S &) { return 1; } }; int f(const char *) { return 2; }
int main() { S s(1); return ::f(s); }
