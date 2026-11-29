long *h();
long g(int *p) { long *(*fp)() = h; return p - fp(); }
int main() { return 0; }
