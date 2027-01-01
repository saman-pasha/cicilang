struct N { int a; };
struct O { static int g(int *p) { return *p; } };
int main() { N n{1}; return O::g(n); }
