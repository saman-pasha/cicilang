#include <string.h>
extern void nn(int *p, int *q) __attribute__((nonnull(1)));

int m(int *q) { int a[2] = {0}; nn(0, 0); nn(q, 0); memcpy(0, q, 3); (void)a; return (int)strlen(0); }
int main(void) { return 0; }
void all(int *a, int n, char *b) __attribute__((nonnull)); void r(void) { all(0, 0, 0); if (0) all(0, 1, 0); }
