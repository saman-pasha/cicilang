struct O { int g(int *p) { return *p; } };
int main() { const int c = 1; O o; return o.g(&c) - 1; }
