__attribute__((alloc_size
(1))) void *(*z1)(char *);
__attribute__((alloc_size
(2))) void *(*z2)(int);
__attribute__((alloc_size(1,
2))) void *(*z3)(int, double);
__attribute__((format(printf,
1, 2))) int (*z4)(int, ...);
__attribute__((format(printf, 1,
2))) int (*z5)(char *);
__attribute__((format(printf,
3, 0))) int (*z6)(char *);
__attribute__((format(printf, 1, 0))) int (*z7)(const char *);
__attribute__((format(printf, 1, 3))) int (*z8)(const char *, ...);
__attribute__((format(printf, 1, 2))) int (*z9)(unsigned char *, ...);
__attribute__((format(printf, 1, 2))) int (*z10)(char **, ...);
__attribute__((nonnull)) int (*z11)();
__attribute__((sentinel)) int (*z12)();
__attribute__((alloc_size(1))) void *(*z13)(long);
__attribute__((alloc_size(1))) void *(*z14)(unsigned);
__attribute__((alloc_size(1))) void *(*z15)(__SIZE_TYPE__);
__attribute__((format(scanf, 1, 2))) int (*z16)(int, ...);
typedef char *CP;
__attribute__((alloc_size(1))) CP (*z17)(int);
__attribute__((format(printf, 2, 1))) int (*z18)(int, char *);
__attribute__((format(printf, 1, 2))) int (*z19)(CP, ...);
__attribute__((format(printf, 1, 2))) int (*z20)(char s[], ...);
__attribute__((alloc_size(1))) void *(*z21)();
__attribute__((format(printf, 1, 2))) int (*z22)();
int (*(*fz1)(void))(int) __attribute__((alloc_size(1)));
int (*(*fz2)(int))(int) __attribute__((alloc_size(1)));
int (*(*fz3)(char *))(int) __attribute__((alloc_size(1)));
int (*(*fz4)(int))(int) __attribute__((nonnull));
int (*(*fz5)(int))(int) __attribute__((sentinel));
typedef void *VP; typedef int TI;
VP (*zt1)(int) __attribute__((alloc_size(2)));
TI (*zt2)(int) __attribute__((alloc_size(1)));
VP (*zt3)(int) __attribute__((alloc_size(1)));
typedef VP VP2; VP2 (*zt4)(char *) __attribute__((alloc_size(1)));
int main(void) { return 0; }
