/* two objects' addresses that nothing orders: no constant */
int a[4], b[4]; extern int w __attribute__((weak));
int d2 = &a[4] == &b[0];
int d3 = &w != 0;
long d4 = &a[1] - &b[1];
int main(void) { return 0; }
