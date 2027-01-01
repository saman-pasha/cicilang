struct X { int v; X(int x) : v(x) {} };
struct Y { int v; Y(int x) : v(x) {} };
int f(X) { return 1; }
int f(Y) { return 2; }
int main() { return f(3); }
