struct X { X() = delete; X(int) {} };
struct W { X x = X(); };
int main() { return 0; }
