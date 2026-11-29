struct S { int *m; };
struct T { S s; int k; };
int main() { long l = 1; T t = { { &l }, 1 }; return *t.s.m - t.k; }
