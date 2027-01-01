struct S { S(int); friend int f(const S &) { return 1; } }; int f(const char *) { return 2; }
int main() { return f(1); }
