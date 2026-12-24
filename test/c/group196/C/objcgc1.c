__attribute__((objc_gc(weak))) int a;
__attribute__((objc_gc(weak))) int *b;
__attribute__((objc_gc(strong))) int c;
__attribute__((objc_gc(strong))) int **d;
struct S {
  __attribute__((objc_gc(weak))) void *p;
  __attribute__((objc_gc(weak))) int q;
  __attribute__((objc_gc(strong))) void *r;
  void *__attribute__((objc_gc(weak))) t;
  __attribute__((objc_gc(weak))) void *u, *v;
};
int f(__attribute__((objc_gc(weak))) int *x, __attribute__((objc_gc(weak))) int y) {
  __attribute__((objc_gc(weak))) int l = 0;
  __attribute__((objc_gc(weak))) int *m = 0;
  return l + (m == 0);
}
typedef __attribute__((objc_gc(weak))) int T;
int *__attribute__((objc_gc(weak))) h;
__attribute__((objc_gc(bogus))) int *i;
__attribute__((objc_gc)) int *j;
__attribute__((objc_gc(1))) int *k;
__attribute__((objc_gc(weak, 2))) int *n;
