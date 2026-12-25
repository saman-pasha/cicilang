// ... beside the C library, and on one line (1.6.214)
#include <stdio.h>
static int cmp(const void *a, const void *b) { return a < b; }
static int cmp(int *a) { return *a; }
void print_all(int n) { printf("%d\n", n); }
void print_all(char *s, int n) { printf("%s\n", s); }
int main(void) { int x = 3; print_all(x); print_all("a", x); return cmp(&x) + cmp(&x, &x); }
static int find2(int *p, int n) { return p[n]; }
int find2(void) { return find2(0, 1) + 1; }
static unsigned hash(const char *s) { return *s; }
static double hash(const int *m) { return hash("a"); }
int g(int a) { return a; }
int g(int a) { return a + find2(0, 2); }
int h(int a) { return a; }
double h(int a) { return a; }
int k(int); int k(double d) { return d; }
int u(void) { return h(1) + g(2) + k(3) + hash("x"); }
int v; double v(int a) { return a; }
int w(int a) { return a; } int w;
