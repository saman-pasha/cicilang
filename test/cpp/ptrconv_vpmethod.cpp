struct O { int g(int *p) { return *p; } };
int main() { int x = 1; void *v = &x; O o; return o.g(v) - 1; }
