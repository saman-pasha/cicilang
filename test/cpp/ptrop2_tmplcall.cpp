template <class T> T *f(T *x) { return x; }
long g(int *p, long *q) { return p - f(q); }
int main() { return 0; }
