struct O { struct N { int a; }; static int g(int *p) { return *p; } static int h(); };
int O::h() { N n{1}; return g(n); }
int main() { return O::h(); }
