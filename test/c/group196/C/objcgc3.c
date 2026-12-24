__weak int a;
__weak int *b;
struct S { __weak void *p; __weak int q; void *__weak r; };
int f(__weak int *x, __weak int y) { __weak int l = 0; return l + y; }
__strong int c;
int *__weak d;
