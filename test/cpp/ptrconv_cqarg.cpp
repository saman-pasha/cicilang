int f(int *p) { return *p; }
int main() { const int c = 1; return f(&c) - 1; }
