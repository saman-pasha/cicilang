int f(int *p) { return p != 0; }
int main() { int x = 1; void *v = &x; return f(v); }
