struct S { int *m; S(const int *q) : m(q) {} };
int main() { int x = 1; S s(&x); return *s.m - 1; }
