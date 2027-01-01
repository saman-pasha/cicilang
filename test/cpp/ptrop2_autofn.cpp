auto f() { return (long *)nullptr; }
long g(int *p) { return p - f(); }
int main() { return 0; }
