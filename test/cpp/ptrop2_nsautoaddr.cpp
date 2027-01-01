namespace n { long x = 1; auto r = &x; }
int g(int *p) { return p == n::r; }
int main() { return 0; }
