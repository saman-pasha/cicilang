#include <stdio.h>
int k(int i) { typedef int T[i++]; T a, b; printf("%d %d %d %d\n", (int)sizeof(T), (int)sizeof a, (int)sizeof b, i); return 0; }
int l(int i) { int (*p)[i++] = 0; printf("%d %d\n", (int)sizeof *p, i); return 0; }
int m(int i) { __typeof__(int[i++]) q; printf("%d %d\n", (int)sizeof q, i); return 0; }
int o(int i, int a[i++]) { return i; }
int main(void) { k(3); l(4); m(5); int z[3]; printf("%d\n", o(3, z)); return 0; }
