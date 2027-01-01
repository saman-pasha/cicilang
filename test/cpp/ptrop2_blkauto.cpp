long g(int *p) { long x = 0; long *q = &x; auto r = q; return p - r; }
int main() { return 0; }
