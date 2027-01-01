struct S { int *m; };
int main() { long l = 1; S s = { &l }; return *s.m - 1; }
