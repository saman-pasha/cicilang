struct S { int v = 1; int f() { return v; } };
int main() { const S s; return s.f(); }
