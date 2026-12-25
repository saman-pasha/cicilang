// (1.6.218) a parameter that points to an array of no bound
int g(int (*p)[]) { return p != 0; }
int g2(int (*p)[], int n) { return (*p)[n]; }
int a[3] = { 4, 5, 6 };
int main(void) { int (*q)[] = &a; return g(&a) + g2(&a, 2) + (*q)[1] - 12; }
