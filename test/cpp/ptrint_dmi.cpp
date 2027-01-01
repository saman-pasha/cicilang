int v;
struct S { int m = &v; };
int main() { S s; return s.m; }
