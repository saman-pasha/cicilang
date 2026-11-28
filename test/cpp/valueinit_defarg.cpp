struct X { X() = delete; int a; };
int f(X x = X()) { return x.a; }
int main() { return f(X{}); }
