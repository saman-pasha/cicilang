struct S { int *m; S(void *v) : m(v) {} };
int main() { int x = 1; S s(&x); return *s.m - 1; }
