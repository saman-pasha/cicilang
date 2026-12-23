extern int v __attribute__((deprecated)); extern int w __attribute__((unavailable)); int y __attribute__((unavailable));
int f(int p __attribute__((deprecated)), int *q __attribute__((unavailable))) { p = 1; p++; int k = p; (void)k; *q = 2; return p + v; }
int main() { v = 2; w = 1; int z = y; return w; }
int uf() __attribute__((unavailable("nf"))); int k2() { return uf(); }
