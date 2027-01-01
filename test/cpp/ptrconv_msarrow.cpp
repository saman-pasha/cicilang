struct N { int a; };
struct O { int g(int *p) { return *p; } };
int main() { O o; O *q = &o; N n{1}; return q->g(n); }
