namespace n { long *q = nullptr; auto r = q; }
long g(int *p) { return p - n::r; }
int main() { return 0; }
