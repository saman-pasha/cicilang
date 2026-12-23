#include <stdio.h>
typedef int a1 __attribute__((aligned(2))); typedef int a1; struct p1 { char c; a1 w; };
typedef int a2 __attribute__((aligned(16))); struct p2 { char c; a2 w; }; typedef int a2 __attribute__((aligned(8))); struct p3 { char c; a2 w; };
typedef int a3; struct p4 { char c; a3 w; }; typedef int a3 __attribute__((aligned(2))); struct p5 { char c; a3 w; };
typedef struct { char c; int i; } r1; typedef r1 r2; struct p6 { char c; r2 w; }; typedef r1 r2 __attribute__((aligned(16))); struct p7 { char c; r2 w; };
typedef int *q1; struct p8 { char c; q1 w; }; typedef int *q1 __attribute__((aligned(2))); struct p9 { char c; q1 w; };
int main(void) { printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof(struct p1), sizeof(struct p2), sizeof(struct p3), sizeof(struct p4), sizeof(struct p5), sizeof(struct p6), sizeof(struct p7), sizeof(struct p8), sizeof(struct p9)); { typedef int a3; struct pa { char c; a3 w; }; printf("%zu\n", sizeof(struct pa)); } return 0; }
