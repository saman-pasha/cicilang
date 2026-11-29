struct N { int a; };
struct O { static int g(int *p) { return *p; } static int g(char *p) { return *p; } };
int main() { N n{1}; return O::g(n); }
