int f(int n, int m) { goto *n; return n; }
int f2(int n, int m) { return n <=> m; }
int f3(int n) { goto *(void *) 0; }
void *t; int f4(int n) { L: goto *t; return &&L == t; }
