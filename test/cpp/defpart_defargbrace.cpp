struct X { X() = delete; X(int) {} };
struct S { int m(X x = X{}) { (void)x; return 0; } };
int main() { S s; return s.m(X(1)); }
