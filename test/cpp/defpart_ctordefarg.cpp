struct X { X() = delete; X(int) {} };
struct S { S(X x = X()) { (void)x; } };
int main() { S s(X(1)); (void)s; return 0; }
