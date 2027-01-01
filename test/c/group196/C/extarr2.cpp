#include <cstdio>
extern int a[]; int *p = a; int a[] = {1, 2, 3}; extern int b[]; int b[4]; extern int c[]; int g() { return sizeof a / sizeof *a + sizeof b; } int t() { int r = 0; for (int x : a) r += x; return r + p[1]; } int c[2] = {7, 8};
int main() { printf("%d %d %d\n", g(), t(), c[1]); }
