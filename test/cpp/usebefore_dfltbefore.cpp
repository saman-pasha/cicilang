int f(int x = later(1)) { return x; }
int later(int x) { return x + 1; }
int main() { return f() - 2; }
