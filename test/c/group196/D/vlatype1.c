#include <stdio.h>
int f(int n) { typedef int T[n]; T a; a[0] = 1; n = 9; printf("%d %d %d\n", (int)sizeof(T), (int)sizeof a, (int)sizeof(int[n])); return a[0]; }
int g(int n) { printf("%d %d %d\n", (int)sizeof(int[n + 1][2]), (int)sizeof(int (*)[n]), (int)sizeof(char[n * 2])); return 0; }
int c = 0; int next(void) { return ++c; }
int h(void) { int s = sizeof(int[next()]); printf("%d %d\n", s, c); s = sizeof(int[next()][next()]); printf("%d %d\n", s, c); s = _Alignof(int[next()]); printf("%d %d\n", s, c); return 0; }
int main(void) { f(3); g(4); h(); return 0; }
