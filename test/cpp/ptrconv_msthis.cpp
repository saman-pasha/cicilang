struct O { int g(int *p) { return *p; } int g(char *p) { return *p; } int h() { long l = 2; return g(&l); } };
int main() { O o; return o.h(); }
