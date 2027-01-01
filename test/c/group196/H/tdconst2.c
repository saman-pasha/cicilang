#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
typedef const struct buf cbuf;
typedef struct buf buf;
typedef const buf cbuf2;
typedef cbuf cbuf3;
typedef cbuf *cbufp;
typedef cbuf *const cbufcp;
static int sum1(const int *p, cbuf *b) { return *p + b->n; }
static int sum2(const int *p, cbuf2 *b) { return *p + b->n; }
static int sum3(const int *p, cbuf3 *b) { return *p + b->n; }
static int sum4(const int *p, cbufp b) { return *p + b->n; }
static int sum5(const int *p, cbufcp b) { return *p + b->n; }
static int sum6(const int *p, volatile cbuf *b) { return *p + b->n; }
int main(void) {
    struct buf v = { malloc(8), 2 };
    if (!v.data) return 1;
    v.data[0] = 40; v.data[1] = 41;
    int *q = &v.data[1];
    printf("%d %d %d %d %d %d\n", sum1(v.data, &v), sum2(q, &v), sum3(&v.data[1], &v), sum4(q, &v), sum5(q, &v), sum6(q, &v));
    printf("%d\n", *q);
    int (*f)(const int *, cbuf *) = sum1;
    printf("%d %d\n", f(q, &v), *q);
    free(v.data);
    return 0;
}
