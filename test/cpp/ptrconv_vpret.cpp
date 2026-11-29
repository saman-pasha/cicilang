int *f(void *v) { return v; }
int main() { int x = 1; return *f(&x) - 1; }
