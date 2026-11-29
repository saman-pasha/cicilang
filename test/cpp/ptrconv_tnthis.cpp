struct N { int a; };
struct O { int g(int *p) { return *p; } int h() { N n{1}; return g(n); } };
int main() { O o; return o.h(); }
