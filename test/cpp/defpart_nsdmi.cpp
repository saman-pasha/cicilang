struct X { X() = delete; X(int) {} };
struct W { X x{}; };
int main() { return 0; }
