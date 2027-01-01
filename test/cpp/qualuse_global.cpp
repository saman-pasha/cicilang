int g(int x) { return ::f(x); }
int f(int x) { return x + 1; }
int main() { return g(1); }
