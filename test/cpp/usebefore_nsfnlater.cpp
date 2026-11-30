namespace m { int f() { return g(); } int g() { return 1; } }
int main() { return m::f() - 1; }
