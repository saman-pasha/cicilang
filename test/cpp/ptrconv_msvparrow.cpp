struct O { int g(int *p) { return *p; } };
int main() { int x = 1; void *v = &x; O o; O *q = &o; return q->g(v) - 1; }
