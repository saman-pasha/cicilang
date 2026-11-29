namespace n { long *q = nullptr; }
long g(int *p) { return p - n::q; }
int main() { return 0; }
