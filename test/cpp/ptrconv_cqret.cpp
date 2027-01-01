int *f(const int *q) { return q; }
int main() { int x = 1; return *f(&x) - 1; }
