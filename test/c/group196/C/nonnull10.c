void (*fp)(int *) __attribute__((nonnull));
void (*fq)(int *, int *) __attribute__((nonnull(2)));
typedef void FT(int *) __attribute__((nonnull));
typedef void (*PT)(int *) __attribute__((nonnull));
int (*se)(int, ...) __attribute__((sentinel));
FT *a; PT b; FT c; struct S { void (*m)(int *) __attribute__((nonnull)); };
void f(struct S *s) { fp(0); (*fp)(0); fq(0, 0); a(0); b(0); c(0); s->m(0); se(1, 2); }
