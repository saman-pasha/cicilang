struct S { S(int); friend int f(const S &) { return 1; } };
int main() { return f(1); }
