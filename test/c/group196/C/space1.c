#include <stdio.h>
#ifdef __x86_64__
#define FS __seg_fs
struct S { int a, b[3]; struct { char c; } d; };
typedef int fsint FS;
__thread long tv = 77; __thread struct S ts = {1, {2, 3, 4}, {5}}; __thread int ta[4] = {6, 7, 8, 9}; __thread float tf = 1.5f; __thread void *tp;
__thread struct { unsigned a : 3, b : 9; } tb = {5, 100};
int main(void) {
    long self = *(long FS *)0; 
    long off = (long)&tv - self;
    long FS *p = (long FS *)off; printf("%ld\n", *p); *p = 5; *p += 2; ++*p; printf("%ld %ld\n", tv, p[0]);
    struct S FS *s = (struct S FS *)((long)&ts - self); printf("%d %d %d\n", s->a, s->b[1], s->d.c); s->b[2] = 11; s->d.c = 'x'; s->a++; printf("%d %d %c\n", ts.a, ts.b[2], ts.d.c);
    fsint *q = (fsint *)((long)ta - self); int sum = 0; for (int i = 0; i < 4; i++) sum += q[i]; q[1] = sum; printf("%d %d\n", sum, ta[1]);
    float FS *f = (float FS *)((long)&tf - self); *f *= 2; printf("%g\n", tf);
    struct S c = *s; printf("%d %d\n", c.a, c.b[2]);
    c.a = 40; *s = c; printf("%d\n", ts.a);
    void *FS *v = (void *FS *)((long)&tp - self); *v = &sum; printf("%d\n", tp == &sum);

    int *volatile *nn = 0; if (tv == 0) { *(int *volatile *)0 = 0; (void)nn; } printf("%d\n", *(void *FS *)0 == __builtin_thread_pointer()); return self == *(long *)self ? 0 : 1; }
#else
int main(void) { printf("%d\n", __builtin_thread_pointer() != 0); return 0; }
#endif
