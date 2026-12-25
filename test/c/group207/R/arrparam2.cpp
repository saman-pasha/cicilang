int f(int a[8]) { int (*pa)[8] = &a; long **q = &a; return pa != 0 && q; }
int main() { int k[8]; int **pa = &k; return f(k); }
