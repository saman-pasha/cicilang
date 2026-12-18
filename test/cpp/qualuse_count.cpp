int f(int x, int y) { return x + y; }
int g(int x) { int f = 2; return ::f(x) + f; }
int f(int x) { return x + 1; }
int main() { return g(1); }
