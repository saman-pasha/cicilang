typedef unsigned long size_t;
#define __sort_noescape __attribute__((__noescape__))
void qsort_b(void *__base, size_t __nel, size_t __width, int (^ _Nonnull __compar)(const void *, const void *) __sort_noescape);
void *bsearch_b(const void *__key, const void *__base, size_t __nel, size_t __width, int (^ _Nonnull __compar)(const void *, const void *) __sort_noescape);
int atexit_b(void (^ _Nonnull)(void));
typedef void (^dispatch_block_t)(void);
int glob_b(const char *, int, int (^)(const char *, int), void *);
int scandir_b(const char *, void ***, int (^)(const void *), int (^)(const void **, const void **));
void (^ _Nullable signal_b(int))(int);
extern dispatch_block_t _Nullable gb;
#ifdef __BLOCKS__
int b = 1;
#endif
#if __has_feature(blocks)
int c = 1;
#endif
#if __has_feature(__blocks__)
int c1 = 1;
#endif
int sorted(int *a, int n) { qsort_b(a, n, sizeof *a, ^(const void *x, const void *y) { return *(const int *)x - *(const int *)y; }); return a[0]; }
