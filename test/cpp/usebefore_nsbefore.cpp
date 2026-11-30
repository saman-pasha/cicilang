namespace n { int f(int x) { return later(x); } int later(int x) { return x + 1; } }
int main() { return n::f(1) - 2; }
