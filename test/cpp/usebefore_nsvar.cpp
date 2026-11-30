namespace n { int f() { return v; } int v = 1; }
int main() { return n::f() - 1; }
