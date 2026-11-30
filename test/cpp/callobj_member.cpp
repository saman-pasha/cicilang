struct S { int m = 4; int f() { return m(1); } };
int main() { S s; return s.f(); }
