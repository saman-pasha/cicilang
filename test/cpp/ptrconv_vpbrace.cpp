struct S { int *m; };
int main() { int x = 1; void *v = &x; S s = { v }; return *s.m - 1; }
