struct S { int f() { return g; } };
int g = 1;
int main() { S s; return s.f() - 1; }
