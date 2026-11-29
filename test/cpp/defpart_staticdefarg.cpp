struct X { X() = delete; X(int) {} };
struct S { static int m(X x = X()) { (void)x; return 0; } };
int main() { return S::m(X(1)); }
