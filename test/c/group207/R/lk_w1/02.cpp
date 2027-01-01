struct S { S(int); template <class T> friend int f(const S &, T) { return 1; } }; int f(const char *, int) { return 2; }
int main() { return f(1, 2); }
