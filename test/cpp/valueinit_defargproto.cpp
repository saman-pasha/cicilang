struct X { X() = delete; int a; };
int f(X x = X());
int main() { return 0; }
