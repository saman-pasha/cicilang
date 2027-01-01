struct N { int a; };
struct O { int g(int *p) { return *p; } };
int main() { O o; N n{1}; return o.g(n, 1); }
