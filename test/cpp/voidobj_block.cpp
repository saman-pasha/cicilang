void g() {}
int main() { struct L { int operator()(int x) const { return x; } } l; return l(g()); }
