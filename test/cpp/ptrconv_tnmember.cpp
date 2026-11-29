struct O { static int g(int *p) { return *p; } int h() { int k = 1; long l = 2; return g(&l) + k; } };
int main() { O o; return o.h(); }
