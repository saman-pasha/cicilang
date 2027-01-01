int f() { int (*p)(int) = later; return p(1); }
int later(int x) { return x + 1; }
int main() { return f() - 2; }
